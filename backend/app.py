from werkzeug.security import generate_password_hash, check_password_hash
from flask import Flask, render_template, request, redirect, session, url_for, abort
import sqlite3
from collections import defaultdict
import os
from datetime import datetime, date, timedelta
from decimal import Decimal, InvalidOperation
import secrets
import math
from calendar import monthrange

app = Flask(__name__)
app.secret_key = os.environ["FLASK_SECRET_KEY"]

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
DB_PATH = os.path.join(BASE_DIR, "expenses.db")


def init_db():
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    cur.execute("""CREATE TABLE IF NOT EXISTS users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT UNIQUE,
        email TEXT,
        password TEXT,
        reset_token TEXT
    )""")

    cur.execute("""CREATE TABLE IF NOT EXISTS expenses (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT,
        amount REAL,
        category TEXT,
        date TEXT,
        user_id INTEGER
    )""")

    cur.executescript("""
        CREATE TABLE IF NOT EXISTS user_budgets (
            user_id INTEGER PRIMARY KEY, monthly_budget REAL NOT NULL DEFAULT 0 CHECK(monthly_budget >= 0),
            FOREIGN KEY(user_id) REFERENCES users(id));
        CREATE TABLE IF NOT EXISTS savings_goals (
            id INTEGER PRIMARY KEY, user_id INTEGER NOT NULL REFERENCES users(id),
            title TEXT NOT NULL, target_cents INTEGER NOT NULL CHECK(target_cents > 0), target_date TEXT NOT NULL);
        CREATE TABLE IF NOT EXISTS savings_entries (
            id INTEGER PRIMARY KEY, goal_id INTEGER NOT NULL REFERENCES savings_goals(id) ON DELETE CASCADE,
            cents INTEGER NOT NULL CHECK(cents != 0), created_at TEXT NOT NULL);
    """)
    conn.commit()
    conn.close()


# 🔐 Register
@app.route("/register", methods=["GET", "POST"])
def register():
    if request.method == "POST":
        username = request.form["username"]
        email = request.form["email"]
        password = generate_password_hash(request.form["password"])

        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()
        try:
            cur.execute(
                "INSERT INTO users (username, email, password) VALUES (?, ?, ?)",
                (username, email, password),
            )
            conn.commit()
        except sqlite3.IntegrityError as exc:
            if exc.sqlite_errorcode != sqlite3.SQLITE_CONSTRAINT_UNIQUE:
                raise
            return render_template("user_exists.html"), 409
        finally:
            conn.close()

        return redirect("/login")

    return render_template("register.html")


# 🔐 Login
@app.route("/login", methods=["GET", "POST"])
def login():
    error = None

    if request.method == "POST":
        username = request.form["username"]
        password = request.form["password"]

        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()
        cur.execute("SELECT * FROM users WHERE username=?", (username,))
        user = cur.fetchone()
        conn.close()

        if user and check_password_hash(user[3], password):
            session["user_id"] = user[0]
            session.pop("attempts", None)
            return redirect("/")
        else:
            session["attempts"] = session.get("attempts", 0) + 1
            error = "Invalid username or password"

            if session["attempts"] >= 4:
                return redirect("/request-reset")

    return render_template("login.html", error=error)


# 🚪 Logout
@app.route("/logout")
def logout():
    session.pop("user_id", None)
    return redirect("/login")


# 🔁 Request Reset
@app.route("/request-reset", methods=["GET", "POST"])
def request_reset():
    message = None

    if request.method == "POST":

        username = request.form["username"]

        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()

        cur.execute("SELECT * FROM users WHERE username=?", (username,))

        user = cur.fetchone()

        if user:

            token = secrets.token_urlsafe(32)

            cur.execute(
                "UPDATE users SET reset_token=? WHERE username=?", (token, username)
            )

            conn.commit()

            reset_link = f"http://127.0.0.1:5002/reset/{token}"

            print("\n")
            print("🔐 PASSWORD RESET LINK")
            print(reset_link)
            print("\n")

            message = "Reset link generated. Check the terminal."

        else:

            message = "Username not found."

        conn.close()

    return render_template("request_reset.html", message=message)


# 🔐 Reset Password
@app.route("/reset/<token>", methods=["GET", "POST"])
def reset(token):
    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute("SELECT * FROM users WHERE reset_token=?", (token,))
    user = cur.fetchone()

    if not user:
        conn.close()
        return "Invalid or expired token"

    if request.method == "POST":
        new_password = generate_password_hash(request.form["password"])

        cur.execute(
            "UPDATE users SET password=?, reset_token=NULL WHERE id=?",
            (new_password, user[0]),
        )
        conn.commit()
        conn.close()

        return redirect("/login")

    conn.close()
    return render_template("reset.html")


def financial_intelligence(budget, spent, now):
    days = monthrange(now.year, now.month)[1]
    remaining_days = days - now.day + 1
    projected = spent / now.day * days
    return {
        "days_remaining": remaining_days,
        "daily_allowance": max(0, budget - spent) / remaining_days if budget > 0 else None,
        "projected": projected,
        "surplus": budget - projected if budget > 0 else None,
    }


# 🏠 Home
@app.route("/")
def index():
    if "user_id" not in session:
        return redirect("/login")

    search = request.args.get("search", "").strip()
    category = request.args.get("category", "").strip()
    now = datetime.now()
    month = now.strftime("%Y-%m")
    with closing(sqlite3.connect(DB_PATH)) as conn:
        user = conn.execute(
            "SELECT username FROM users WHERE id=?", (session["user_id"],)
        ).fetchone()
        if not user:
            session.pop("user_id", None)
            return redirect("/login")
        rows = conn.execute(
            "SELECT * FROM expenses WHERE user_id=? ORDER BY date DESC, id DESC",
            (session["user_id"],),
        ).fetchall()
    data = [
        r
        for r in rows
        if search.lower() in r[1].lower() and category.lower() in r[3].lower()
    ]
    total = sum(r[2] for r in rows if r[4][:7] == month)
    amounts = [r[2] for r in rows]
    with closing(sqlite3.connect(DB_PATH)) as conn:
        row = conn.execute("SELECT monthly_budget FROM user_budgets WHERE user_id=?", (session["user_id"],)).fetchone()
        budget = row[0] if row else 0
    percent = total / budget * 100 if budget > 0 else 0
    return render_template(
        "index.html",
        expenses=data,
        intelligence=financial_intelligence(budget, total, now),
        username=user[0],
        month_label=now.strftime("%B %Y"),
        total=total,
        budget=budget,
        csrf=profile_token(),
        remaining=max(0, budget - total),
        overspent=max(0, total - budget) if budget else 0,
        percent=percent,
        progress=max(0, min(100, percent)),
        search=search,
        category=category,
        transaction_count=len(rows),
        highest_expense=max(amounts, default=0),
        lowest_expense=min(amounts, default=0),
        average_expense=sum(amounts) / len(rows) if rows else 0,
    )


@app.route("/set_budget", methods=["POST"])
def set_budget():
    if "user_id" not in session:
        return redirect("/login")
    verify_profile_token()
    try:
        budget = float(request.form.get("budget", ""))
        if not math.isfinite(budget) or budget < 0:
            raise ValueError
    except ValueError:
        return redirect(url_for("index", budget_error=1))
    with closing(sqlite3.connect(DB_PATH)) as conn, conn:
        conn.execute("INSERT INTO user_budgets(user_id, monthly_budget) VALUES (?, ?) ON CONFLICT(user_id) DO UPDATE SET monthly_budget=excluded.monthly_budget", (session["user_id"], budget))
    return redirect("/")


# ➕ Add
@app.route("/add", methods=["GET", "POST"])
def add():
    if "user_id" not in session:
        return redirect("/login")

    if request.method == "POST":
        title = request.form["title"]
        amount = request.form["amount"]
        category = request.form["category"]
        date = request.form["date"]
        user_id = session["user_id"]

        conn = sqlite3.connect(DB_PATH)
        cur = conn.cursor()
        cur.execute(
            "INSERT INTO expenses (title, amount, category, date, user_id) VALUES (?, ?, ?, ?, ?)",
            (title, amount, category, date, user_id),
        )
        conn.commit()
        conn.close()

        return redirect("/")

    return render_template("add.html")


# ❌ Delete (secure)
@app.route("/delete/<int:id>")
def delete(id):
    if "user_id" not in session:
        return redirect("/login")

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute(
        "DELETE FROM expenses WHERE id=? AND user_id=?", (id, session["user_id"])
    )
    conn.commit()
    conn.close()

    return redirect("/")


# ✏️ Edit (secure)
@app.route("/edit/<int:id>", methods=["GET", "POST"])
def edit(id):
    if "user_id" not in session:
        return redirect("/login")

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()

    if request.method == "POST":
        title = request.form["title"]
        amount = request.form["amount"]
        category = request.form["category"]
        date = request.form["date"]

        cur.execute(
            """
            UPDATE expenses
            SET title=?, amount=?, category=?, date=?
            WHERE id=? AND user_id=?
        """,
            (title, amount, category, date, id, session["user_id"]),
        )

        conn.commit()
        conn.close()
        return redirect("/")

    cur.execute(
        "SELECT * FROM expenses WHERE id=? AND user_id=?", (id, session["user_id"])
    )
    expense = cur.fetchone()
    conn.close()

    if not expense:
        return "Unauthorized access"

    return render_template("edit.html", expense=expense)


# 📊 Analytics
@app.route("/analytics")
def analytics():
    if "user_id" not in session:
        return redirect("/login")

    conn = sqlite3.connect(DB_PATH)
    cur = conn.cursor()
    cur.execute(
        "SELECT category, amount, date FROM expenses WHERE user_id=?",
        (session["user_id"],),
    )
    data = cur.fetchall()
    conn.close()

    category_totals = defaultdict(float)
    monthly_totals = defaultdict(float)
    total = 0

    for category, amount, date in data:
        category_totals[category] += amount
        total += amount
        monthly_totals[date[:7]] += amount

    total_expenses = len(data)
    average = total / total_expenses if total_expenses else 0
    top_category = (
        max(category_totals, key=category_totals.get) if category_totals else "None"
    )

    # 🔮 Prediction
    prediction = None
    now = datetime.now()
    current_month = now.strftime("%Y-%m")

    if current_month in monthly_totals:
        current_spent = monthly_totals[current_month]
        today = now.day
        if today > 0:
            prediction = financial_intelligence(0, current_spent, now)["projected"]

    # 🧠 Insights
    insights = []

    if top_category != "None":
        insights.append(f"You spend most on {top_category}")

    if total > 5000:
        insights.append("⚠️ Your total spending is quite high")

    sorted_months = sorted(monthly_totals.keys())
    sorted_values = [monthly_totals[m] for m in sorted_months]

    if len(sorted_values) >= 2:
        if sorted_values[-1] > sorted_values[-2]:
            insights.append("📈 Spending increased compared to last month")
        else:
            insights.append("📉 Spending decreased compared to last month")

    return render_template(
        "analytics.html",
        total=total,
        average=average,
        top_category=top_category,
        categories=list(category_totals.keys()),
        amounts=list(category_totals.values()),
        months=sorted_months,
        monthly_amounts=sorted_values,
        insights=insights,
        prediction=prediction,
    )


# Profile and account settings
from contextlib import closing


def profile_user():
    with closing(sqlite3.connect(DB_PATH)) as conn:
        return conn.execute(
            "SELECT id, username, email, password FROM users WHERE id=?",
            (session.get("user_id"),),
        ).fetchone()


def profile_token():
    if "profile_csrf" not in session:
        session["profile_csrf"] = secrets.token_urlsafe(32)
    return session["profile_csrf"]


def verify_profile_token():
    token = session.get("profile_csrf", "")
    if not token or not secrets.compare_digest(token, request.form.get("csrf", "")):
        abort(400)


@app.route("/profile")
def profile():
    user = profile_user()
    if not user:
        return redirect("/login")
    with closing(sqlite3.connect(DB_PATH)) as conn:
        count, total = conn.execute(
            "SELECT COUNT(*), COALESCE(SUM(amount), 0) FROM expenses WHERE user_id=?",
            (user[0],),
        ).fetchone()
    return render_template(
        "profile.html",
        user=user,
        count=count,
        total=total,
        saved=session.pop("profile_saved", None),
    )


@app.route("/profile/edit", methods=["GET", "POST"])
def edit_profile():
    user = profile_user()
    if not user:
        return redirect("/login")
    error = None
    username, email = user[1:3]
    if request.method == "POST":
        verify_profile_token()
        username = request.form.get("username", "").strip()
        email = request.form.get("email", "").strip()
        if not username or not email or "@" not in email:
            error = "Enter a valid username and email."
        elif not check_password_hash(user[3], request.form.get("current_password", "")):
            error = "Current password is incorrect."
        else:
            try:
                with closing(sqlite3.connect(DB_PATH)) as conn, conn:
                    conn.execute(
                        "UPDATE users SET username=?, email=? WHERE id=?",
                        (username, email, user[0]),
                    )
                session["profile_saved"] = "Profile updated successfully."
                return redirect(url_for("profile"))
            except sqlite3.IntegrityError:
                error = "That username is already taken."
    return render_template(
        "edit_profile.html",
        username=username,
        email=email,
        error=error,
        csrf=profile_token(),
    )


@app.route("/profile/password", methods=["GET", "POST"])
def change_password():
    user = profile_user()
    if not user:
        return redirect("/login")
    error = None
    if request.method == "POST":
        verify_profile_token()
        password = request.form.get("new_password", "")
        if not check_password_hash(user[3], request.form.get("current_password", "")):
            error = "Current password is incorrect."
        elif len(password) < 8:
            error = "Use at least 8 characters."
        elif password != request.form.get("confirm_password"):
            error = "Passwords do not match."
        else:
            with closing(sqlite3.connect(DB_PATH)) as conn, conn:
                conn.execute(
                    "UPDATE users SET password=?, reset_token=NULL WHERE id=?",
                    (generate_password_hash(password), user[0]),
                )
            session.pop("profile_csrf", None)
            session["profile_saved"] = "Password changed successfully."
            return redirect(url_for("profile"))
    return render_template("change_password.html", error=error, csrf=profile_token())


@app.route("/privacy")
def privacy_policy():
    return render_template("privacy_policy.html")



# Dream Purchase Tracker: integer paise, independent of expenses.
def money_cents(value):
    try:
        amount = Decimal(value)
        if not amount.is_finite() or not 0 < amount <= Decimal("1000000000") or amount != amount.quantize(Decimal("0.01")):
            raise ValueError
        return int(amount * 100)
    except (InvalidOperation, ValueError):
        raise ValueError("Enter a positive amount with at most two decimal places.")


@app.route("/dreams", methods=["GET", "POST"])
def dreams():
    user = profile_user()
    if not user:
        return redirect("/login")
    error = None
    today = date.today()
    with closing(sqlite3.connect(DB_PATH)) as conn:
        conn.row_factory = sqlite3.Row
        conn.execute("PRAGMA foreign_keys=ON")
        if request.method == "POST":
            verify_profile_token()
            try:
                with conn:
                    conn.execute("BEGIN IMMEDIATE")
                    action = request.form.get("action")
                    if action == "create":
                        title = request.form.get("title", "").strip()
                        target = money_cents(request.form.get("amount", ""))
                        deadline = date.fromisoformat(request.form.get("deadline", ""))
                        if not title or len(title) > 100 or deadline < today:
                            raise ValueError("Enter a goal name and a target date today or later.")
                        conn.execute("INSERT INTO savings_goals(user_id,title,target_cents,target_date) VALUES (?,?,?,?)", (user[0],title,target,deadline.isoformat()))
                    elif action in ("deposit", "withdraw", "delete"):
                        goal = conn.execute("SELECT * FROM savings_goals WHERE id=? AND user_id=?", (request.form.get("goal_id"),user[0])).fetchone()
                        if not goal:
                            abort(404)
                        if action == "delete":
                            conn.execute("DELETE FROM savings_goals WHERE id=? AND user_id=?", (goal["id"],user[0]))
                        else:
                            cents = money_cents(request.form.get("amount", ""))
                            saved = conn.execute("SELECT COALESCE(SUM(cents),0) FROM savings_entries WHERE goal_id=?", (goal["id"],)).fetchone()[0]
                            if action == "withdraw":
                                if cents > saved:
                                    raise ValueError("Withdrawal exceeds saved amount.")
                                cents = -cents
                            conn.execute("INSERT INTO savings_entries(goal_id,cents,created_at) VALUES (?,?,?)", (goal["id"],cents,datetime.now().isoformat(timespec="seconds")))
                    else:
                        abort(400)
                return redirect(url_for("dreams"))
            except ValueError as exc:
                error = str(exc)
        goals = []
        for row in conn.execute("SELECT * FROM savings_goals WHERE user_id=? ORDER BY id DESC", (user[0],)):
            goal = dict(row)
            history = conn.execute("SELECT * FROM savings_entries WHERE goal_id=? ORDER BY id DESC", (row["id"],)).fetchall()
            saved = sum(entry["cents"] for entry in history)
            remaining = max(0,row["target_cents"]-saved)
            days = max(0,(date.fromisoformat(row["target_date"])-today).days)
            goal.update(saved=saved,remaining=remaining,progress=min(100,saved/row["target_cents"]*100),days=days,daily=remaining/max(1,days),monthly=remaining/max(1,days)*30.4375 if days >= 31 else remaining,history=history)
            goals.append(goal)
    return render_template("dreams.html", goals=goals, error=error, today=today.isoformat(), csrf=profile_token())


if __name__ == "__main__":
    init_db()
    app.run(host="0.0.0.0", port=5002, debug=True)
