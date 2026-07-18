# SmartQueue – Hospital OPD Token & Queue Management System
## Complete Project Documentation + Interview Preparation Guide

---

## 1. PROJECT OVERVIEW

### What is SmartQueue?
SmartQueue is a **web-based Hospital OPD (Out-Patient Department) Queue Management System**
that eliminates physical token counters and manual queue-calling in hospitals and clinics.
Patients receive a digital token number upon registration; doctors and receptionists manage
the queue flow (call next, mark complete, cancel) from a live dashboard that auto-refreshes
every 30 seconds.

### Why this problem?
In Indian government hospitals and mid-size private clinics, patients still queue physically
for hours, unaware of their position. SmartQueue makes the process transparent, orderly,
and faster—directly relevant to India's healthcare digitisation push (ABDM / Ayushman Bharat).

---

## 2. TECH STACK

| Layer        | Technology                         | Why used                                          |
|--------------|------------------------------------|---------------------------------------------------|
| Language     | Java 17                            | Core language; switch expressions, text blocks    |
| Web tier     | Jakarta Servlet 6 + JSP 3.1        | MVC pattern without heavy frameworks              |
| Frontend     | HTML5, CSS3, Bootstrap 5.3         | Responsive UI; no JavaScript framework            |
| AJAX         | Vanilla Fetch API (ES6)            | Dynamic doctor dropdown without page reload       |
| Database     | MySQL 8.x                          | Relational data; ACID transactions for token gen  |
| Data access  | JDBC (java.sql.*)                  | Raw SQL; no ORM — shows SQL knowledge directly    |
| Security     | SHA-256 password hashing           | Stateless hash; session-based auth via Filter     |
| Build        | Apache Maven                       | Dependency management, WAR packaging              |
| Server       | Apache Tomcat 10.1                 | Jakarta EE 10 compatible servlet container        |

---

## 3. PROJECT ARCHITECTURE

```
Browser (HTML/CSS/Bootstrap/JS)
        │  HTTP request
        ▼
[ AuthFilter ]          ← intercepts every request; checks session
        │ (if authenticated)
        ▼
[ Servlet Layer ]
  LoginServlet          → /login
  DashboardServlet      → /dashboard
  TokenServlet          → /token  (generate, callNext, complete, cancel, queue view)
  DoctorFetchServlet    → /api/doctors  (JSON endpoint – AJAX)
  LogoutServlet         → /logout
        │
        ▼
[ DAO Layer ]           ← all SQL lives here; no SQL in Servlets
  AdminDAO
  DepartmentDAO
  DoctorDAO
  PatientDAO
  TokenDAO              ← uses JDBC transactions for atomic token generation
        │
        ▼
[ Utility ]
  DBConnection          ← JDBC connection factory (DriverManager)
  PasswordUtil          ← SHA-256 hashing
        │
        ▼
[ MySQL Database ]
  departments / doctors / patients / tokens / daily_counter / admin_users
```

### MVC Mapping
- **Model** → `com.smartqueue.model.*` (POJO classes with getters/setters)
- **View**  → `WEB-INF/views/*.jsp` (Bootstrap-styled JSP pages)
- **Controller** → `com.smartqueue.servlet.*` (Servlet classes)

---

## 4. DATABASE DESIGN

### Why a `daily_counter` table?
Token numbers reset to 1 every day per department (OPD-1 might have tokens 1–40 on Monday
and restart at 1 on Tuesday). A dedicated counter table with `ON DUPLICATE KEY UPDATE`
combined with a JDBC transaction guarantees no two receptionists generate the same token
number simultaneously—this is the **race condition prevention** mechanism.

### Key SQL Concepts Used
- **DDL**: CREATE TABLE, ALTER TABLE, constraints, FOREIGN KEY
- **DML**: INSERT, UPDATE, SELECT, subqueries
- **Transactions**: BEGIN / COMMIT / ROLLBACK (managed via JDBC `setAutoCommit(false)`)
- **Views**: `v_queue_status` joins 4 tables with ROW_NUMBER() window function
- **Indexes**: PRIMARY KEY auto-indexes; UNIQUE on (dept_id, visit_date) in daily_counter
- **ENUM**: status column restricts values at DB level (WAITING/IN_PROGRESS/COMPLETED/CANCELLED)

---

## 5. WORKFLOW (End-to-End Flow)

```
1. Receptionist logs in  →  LoginServlet authenticates via AdminDAO (SHA-256 compare)
                            Session created; AuthFilter allows subsequent requests

2. Dashboard loads       →  DashboardServlet fetches today's WAITING tokens + dept list
                            JSP renders stat cards + live queue table
                            Page auto-refreshes every 30s via JavaScript setTimeout

3. New patient arrives   →  Receptionist opens "Generate Token" form
                            Selects department → JavaScript Fetch hits /api/doctors
                            DoctorFetchServlet returns JSON; dropdown is populated dynamically
                            Form submitted → TokenServlet.generate() called

4. Token generation      →  PatientDAO.insert() saves patient; returns patient_id
                            TokenDAO.generateToken() opens a JDBC transaction:
                              a) UPSERT daily_counter (atomic increment)
                              b) Read back the new token number
                              c) INSERT into tokens table
                              d) COMMIT
                            Token Slip JSP is rendered with printable details

5. Doctor calls patient  →  Receptionist clicks "Call" on dashboard
                            POST /token?action=callNext  →  UPDATE status='IN_PROGRESS'
                            Redirects back to queue view

6. Consultation done     →  Receptionist clicks "Done"
                            POST /token?action=complete →  UPDATE status='COMPLETED', completed_at=NOW()

7. Patient doesn't show  →  "Cancel" →  UPDATE status='CANCELLED'
```

---

## 6. INTERVIEW QUESTIONS & ANSWERS

---

### ─── CORE JAVA ───────────────────────────────────────────

**Q1: What is OOP? How did you apply it in this project?**

A: OOP is Object-Oriented Programming with four pillars: Encapsulation, Inheritance, Polymorphism, Abstraction.
- **Encapsulation**: Model classes (Patient, Token, etc.) have private fields with public getters/setters. The internal state is hidden and controlled.
- **Abstraction**: The Servlet only calls `tokenDAO.generateToken()` — it doesn't know the internal transaction logic. The DAO hides complexity.
- **Inheritance**: All Servlets extend `HttpServlet`. AuthFilter implements the `Filter` interface.
- **Polymorphism**: `doGet()` and `doPost()` are overridden in each Servlet — method overriding (runtime polymorphism).

---

**Q2: What is the difference between method overloading and method overriding?**

A: Overloading is compile-time polymorphism — same method name, different parameters, in the same class.
Overriding is runtime polymorphism — subclass redefines a method from the parent class with the same signature.
In my project, HttpServlet defines `doGet()` and I override it in `LoginServlet` to handle GET requests.

---

**Q3: What is a static method? Why is `DBConnection.getConnection()` static?**

A: A static method belongs to the class, not any instance — it can be called without creating an object.
`getConnection()` is static because you never need a DBConnection object; you just need a connection.
It's a utility/factory method. The static block `static { Class.forName(...) }` loads the JDBC driver once when the class loads.

---

**Q4: What are access modifiers in Java?**

A: `private` — same class only; `default` — same package; `protected` — same package + subclasses; `public` — everywhere.
In the model classes, fields are `private` to enforce encapsulation, and methods are `public` for external access.

---

**Q5: What is the difference between == and .equals()?**

A: `==` compares references (memory addresses). `.equals()` compares content.
For Strings and objects in Java, always use `.equals()`. In my `AuthFilter` I use `.equals()` to compare the action parameter strings.

---

**Q6: What is a try-with-resources? Why did you use it in the DAO?**

A: A Java 7+ feature. Resources declared in `try(...)` are automatically closed when the block exits, even if an exception occurs.
In the DAO, `Connection`, `PreparedStatement`, and `ResultSet` all implement `AutoCloseable`.
Without try-with-resources, forgetting to call `.close()` causes connection leaks — the DB runs out of connections.

---

**Q7: What is the difference between checked and unchecked exceptions?**

A: Checked exceptions must be declared in the method signature (`throws SQLException`) or handled with try-catch.
Unchecked (RuntimeExceptions) don't need to be declared.
`SQLException` is checked — I either catch it in the DAO or propagate it to the Servlet which wraps it in a `ServletException`.

---

### ─── SQL & DATABASE ─────────────────────────────────────

**Q8: What is JDBC? How does it work in your project?**

A: JDBC (Java Database Connectivity) is an API that lets Java talk to relational databases.
Flow: Load driver → Get Connection → Create PreparedStatement → Execute → Process ResultSet → Close.
In my project, `DBConnection.getConnection()` handles the connection; DAOs use PreparedStatements to run SQL safely.

---

**Q9: Why PreparedStatement over Statement?**

A: Two reasons:
1. **SQL Injection prevention**: Parameters are passed separately (`?` placeholders), so user input is never treated as SQL code.
2. **Performance**: The DB can precompile and cache the query plan. For repeated inserts (many patients), this is faster.

---

**Q10: What is a database transaction? Where did you use one?**

A: A transaction is a unit of work where either ALL operations succeed (commit) or NONE do (rollback).
In `TokenDAO.generateToken()`, I use `con.setAutoCommit(false)` to start a manual transaction that:
1. Upserts the daily counter (increments token number atomically)
2. Reads back the counter
3. Inserts the new token row
If the INSERT fails after the counter was incremented, the rollback restores the counter — no phantom token numbers.

---

**Q11: What are SQL Joins? Which ones did you use?**

A: Joins combine rows from multiple tables based on a related column.
- **INNER JOIN** (used as plain JOIN): Only matching rows. In `buildJoinSql()`, I join tokens with patients, departments, and doctors — only tokens with valid patient/dept/doctor data are returned.
I also have a DB VIEW (`v_queue_status`) that joins 4 tables and uses `ROW_NUMBER()` OVER to calculate queue position.

---

**Q12: What is an index? Does your schema have any?**

A: An index speeds up SELECT queries by creating a sorted lookup structure (like a book's index).
In my schema: PRIMARY KEY auto-creates a clustered index. The `UNIQUE KEY uq_dept_date (dept_id, visit_date)` in `daily_counter` creates a unique index — this makes the `ON DUPLICATE KEY UPDATE` upsert work correctly and enforces the constraint at DB level.

---

**Q13: What is the difference between DELETE, TRUNCATE, and DROP?**

A: DELETE removes specific rows (can be rolled back, WHERE clause supported). TRUNCATE removes all rows faster (can't rollback in most DBs, resets auto-increment). DROP removes the entire table structure. In my project, I only use UPDATE (status changes) — we never delete patient records for audit reasons.

---

### ─── SERVLETS & WEB ──────────────────────────────────────

**Q14: What is a Servlet? What is the Servlet lifecycle?**

A: A Servlet is a Java class that handles HTTP requests. Lifecycle:
1. `init()` — called once when servlet is loaded; initialize resources
2. `service()` — called for each request; dispatches to `doGet()` or `doPost()`
3. `destroy()` — called once when server shuts down; release resources
My Servlets override `doGet()` and `doPost()` without overriding `init()`/`destroy()` because I have no per-instance resources.

---

**Q15: What is the difference between doGet() and doPost()?**

A: GET requests fetch data; parameters are visible in the URL; can be bookmarked; idempotent (safe to repeat).
POST sends data in the request body; not cached; used for data modification.
In my project: `doGet()` shows forms and queues; `doPost()` creates patients, tokens, and status changes — because those modify the database.

---

**Q16: What is a Filter? How does AuthFilter work?**

A: A Filter intercepts HTTP requests before they reach a Servlet. It can inspect, modify, or block requests.
`AuthFilter` is mapped to `/*` so it intercepts every URL. It checks if the session has a `user` attribute.
If not (unauthenticated), it redirects to `/login`. Public URLs (login, CSS, JS) are whitelisted. This is the **Interceptor pattern**.

---

**Q17: What is a session? How is authentication managed?**

A: An HTTP session maintains state across multiple requests (HTTP is stateless). The server creates a session with a unique session ID stored in the browser cookie (JSESSIONID).
When login succeeds, I call `req.getSession(true)` and store the `AdminUser` object with `session.setAttribute("user", user)`.
Every page the user visits, AuthFilter calls `req.getSession(false)` and checks if `"user"` is present.

---

**Q18: What is the difference between forward and redirect?**

A: Forward (`req.getRequestDispatcher().forward()`) — happens server-side; browser URL doesn't change; used after fetching data before rendering a JSP view.
Redirect (`resp.sendRedirect()`) — sends HTTP 302 to browser; browser makes a new request; URL changes. I redirect after POST operations (POST-Redirect-GET pattern) to prevent form re-submission on browser refresh.

---

**Q19: What is the POST-Redirect-GET pattern? Did you use it?**

A: After a successful POST (like calling a patient or marking complete), instead of forwarding to a view, I redirect to the queue GET URL. This prevents the browser from re-submitting the form if the user presses F5. Yes, used in `updateStatus()` in TokenServlet.

---

**Q20: How does the AJAX doctor dropdown work?**

A: When the receptionist selects a department, a JavaScript `fetch()` call hits `/api/doctors?deptId=X`.
`DoctorFetchServlet` queries the DB, manually builds a JSON string, and writes it to the response.
JavaScript parses the JSON and dynamically builds `<option>` elements in the doctor dropdown.
This avoids a full page reload and demonstrates client-server communication without a JS framework.

---

### ─── DESIGN & ARCHITECTURE ──────────────────────────────

**Q21: What is MVC? How does your project implement it?**

A: MVC (Model-View-Controller) is a design pattern separating concerns:
- **Model** (com.smartqueue.model) — plain Java objects representing data (Token, Patient, etc.)
- **View** (WEB-INF/views/*.jsp) — presentation layer; HTML + Bootstrap
- **Controller** (com.smartqueue.servlet) — handles requests, calls DAOs, sets attributes, forwards to JSP
The Servlet acts as the controller: it never builds HTML, and the JSP never calls the DB.

---

**Q22: What is the DAO pattern?**

A: DAO (Data Access Object) is a design pattern that abstracts database operations behind an interface/class.
`TokenDAO`, `PatientDAO` etc. contain all SQL for their respective tables.
Servlets call DAO methods; they never write SQL directly. This means:
- If I switch from MySQL to PostgreSQL, I only change the DAO.
- If I switch from JDBC to Hibernate, the Servlet code stays the same.

---

**Q23: Why did you put the JDBC Driver load in a static block?**

A: `Class.forName("com.mysql.cj.jdbc.Driver")` registers the driver with Java's DriverManager.
A static block runs exactly once when the class is first loaded by the JVM — not every time you get a connection.
This is the correct place for one-time initialization in a utility class.

---

**Q24: What is a race condition? How did you handle it in token generation?**

A: A race condition occurs when two threads/processes access shared data concurrently and the outcome depends on timing.
Example: Receptionist A and B both read the counter as 5 and both insert token #6.
Solution: MySQL's `INSERT ... ON DUPLICATE KEY UPDATE last_token = last_token + 1` is a single atomic SQL statement — the DB's row locking ensures only one increments at a time. I wrap this in a JDBC transaction for consistency.

---

**Q25: How would you improve this project further?**

A: Several ways:
1. **Connection pooling** (HikariCP) — instead of creating a new connection per request; much faster
2. **REST API** — expose JSON endpoints for a future React/mobile frontend
3. **WebSockets** — real-time queue updates instead of polling every 30s
4. **SMS notifications** — integrate an SMS API (e.g., Twilio/MSG91) to alert patients when their turn is near
5. **BCrypt password hashing** — SHA-256 is fast, which is bad for passwords; BCrypt is deliberately slow
6. **Role-based access** — Doctors should only see complete/cancel; Admins can manage departments

---

## 7. HOW TO RUN THE PROJECT

### Prerequisites
- Java 17+
- Apache Maven 3.9+
- Apache Tomcat 10.1+
- MySQL 8.x

### Steps
```bash
# 1. Clone / download the project
git clone https://github.com/YOUR_USERNAME/SmartQueue.git
cd SmartQueue

# 2. Create the database
mysql -u root -p < sql/schema.sql

# 3. Update DB credentials in:
#    src/main/java/com/smartqueue/util/DBConnection.java
#    Change PASSWORD = "your_password_here" to your MySQL password

# 4. Build the WAR file
mvn clean package

# 5. Copy WAR to Tomcat
cp target/SmartQueue.war $TOMCAT_HOME/webapps/

# 6. Start Tomcat
$TOMCAT_HOME/bin/startup.sh   # Linux/Mac
$TOMCAT_HOME/bin/startup.bat  # Windows

# 7. Open in browser
http://localhost:8080/SmartQueue

# Default credentials: admin / admin123
```

---

## 8. RESUME DESCRIPTION (copy this exactly)

**SmartQueue – Hospital OPD Queue Management System** (Java, Servlet, JSP, JDBC, MySQL, Bootstrap)  [GitHub]
- Built a full-stack hospital OPD queue management system using Java Servlets (MVC pattern), JSP views,
  and JDBC with MySQL, enabling paperless token generation and real-time queue tracking for multiple departments.
- Implemented JDBC transactions with atomic counter increment to prevent race conditions in concurrent token
  generation; used Servlet Filter for session-based authentication across all routes.
- Integrated a Vanilla JS Fetch API for dynamic doctor dropdown (AJAX), designed a normalised 6-table MySQL
  schema with Views and ENUM constraints, and applied the DAO pattern to decouple business logic from SQL.

---

## 9. FOLDER STRUCTURE (for GitHub README)

```
SmartQueue/
├── pom.xml                            ← Maven build config
├── sql/
│   └── schema.sql                     ← Full DB schema + seed data
└── src/main/
    ├── java/com/smartqueue/
    │   ├── dao/                       ← Data Access Objects (JDBC SQL layer)
    │   │   ├── AdminDAO.java
    │   │   ├── DepartmentDAO.java
    │   │   ├── DoctorDAO.java
    │   │   ├── PatientDAO.java
    │   │   └── TokenDAO.java          ← Core business logic + transaction
    │   ├── model/                     ← POJO model classes
    │   │   ├── AdminUser.java
    │   │   ├── Department.java
    │   │   ├── Doctor.java
    │   │   ├── Patient.java
    │   │   └── Token.java
    │   ├── servlet/                   ← Controllers (MVC)
    │   │   ├── AuthFilter.java
    │   │   ├── DashboardServlet.java
    │   │   ├── DoctorFetchServlet.java
    │   │   ├── LoginServlet.java
    │   │   ├── LogoutServlet.java
    │   │   └── TokenServlet.java
    │   └── util/
    │       ├── DBConnection.java
    │       └── PasswordUtil.java
    └── webapp/
        ├── index.jsp
        └── WEB-INF/
            ├── web.xml
            └── views/
                ├── dashboard.jsp
                ├── generate_token.jsp
                ├── login.jsp
                ├── navbar.jsp
                ├── queue.jsp
                └── token_slip.jsp
```
