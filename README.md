# 🏥 SmartQueue – Hospital OPD Queue Management System

> A full-stack Java web application that digitises hospital OPD token queues — eliminating
> physical waiting lines with real-time queue tracking and printable token slips.

![Java](https://img.shields.io/badge/Java-17-orange?style=flat-square&logo=java)
![MySQL](https://img.shields.io/badge/MySQL-8.x-blue?style=flat-square&logo=mysql)
![Bootstrap](https://img.shields.io/badge/Bootstrap-5.3-purple?style=flat-square&logo=bootstrap)
![Tomcat](https://img.shields.io/badge/Tomcat-10.1-yellow?style=flat-square)

---

## Problem Statement

In Indian government and mid-size private hospitals, patients queue physically for OPD
consultations — often waiting hours without knowing their position. Receptionists manage
this manually with paper slips. SmartQueue replaces this with a web-based token system
that is transparent, efficient, and easy to operate.

---

## Features

| Feature | Description |
|---|---|
| 🎫 Token Generation | Register patient + auto-assign sequential token per dept per day |
| 📋 Live Dashboard | Real-time stats (waiting / in-progress / completed) + queue view |
| 🔔 Call Management | Call next patient, mark as done, or cancel tokens |
| 🖨️ Printable Slips | Token slip with patient name, dept, doctor, room number |
| 🔐 Role-based Login | Admin and Receptionist roles; session-based auth |
| 🔄 Auto-Refresh | Dashboard and queue views refresh every 30 seconds |
| ⚡ AJAX Dropdowns | Doctor list loads dynamically per department (no page reload) |

---

## Tech Stack

- **Backend**: Java 17, Jakarta Servlet 6, JSP 3.1
- **Frontend**: HTML5, CSS3, Bootstrap 5.3, Vanilla JS (Fetch API)
- **Database**: MySQL 8.x with JDBC (no ORM)
- **Build**: Apache Maven 3.9
- **Server**: Apache Tomcat 10.1

---

## Architecture

```
MVC Pattern
├── Model     → com.smartqueue.model  (POJO classes)
├── View      → WEB-INF/views/*.jsp   (Bootstrap JSP pages)
└── Controller→ com.smartqueue.servlet (Servlet classes)

DAO Pattern
└── com.smartqueue.dao  (all SQL; JDBC transactions)
```

---

## Quick Start

### Prerequisites
- Java 17+, Maven 3.9+, Tomcat 10.1+, MySQL 8.x

```bash
# 1. Clone
git clone https://github.com/YOUR_USERNAME/SmartQueue.git && cd SmartQueue

# 2. Setup database
mysql -u root -p < sql/schema.sql

# 3. Set your MySQL password in:
#    src/main/java/com/smartqueue/util/DBConnection.java

# 4. Build
mvn clean package

# 5. Deploy and start
cp target/SmartQueue.war $TOMCAT_HOME/webapps/
$TOMCAT_HOME/bin/startup.sh

# 6. Open  →  http://localhost:8080/SmartQueue
#    Login →  admin / admin123
```

---

## Database Schema

```
departments  ←── doctors
     │               │
     └──── tokens ───┘
               │
            patients

daily_counter  (atomic token number per dept per day)
admin_users    (login credentials)
```

---

## Key Implementation Highlights

- **JDBC Transactions**: Token generation uses `setAutoCommit(false)` + `ON DUPLICATE KEY UPDATE`
  to atomically increment daily counters and prevent duplicate token numbers under concurrent load.

- **Servlet Filter**: `AuthFilter` guards all routes; unauthenticated requests are redirected
  to `/login` before reaching any Servlet.

- **DAO Pattern**: All SQL is isolated in DAO classes. Servlets have zero SQL. Switching from
  MySQL to PostgreSQL would require changes only in the DAO layer.

- **POST-Redirect-GET**: Status change POSTs redirect to the queue GET URL, preventing
  accidental double-submission on browser refresh.

---

## License
MIT
