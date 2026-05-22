## SmartQueue - Hospital OPD Token Queue Management System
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
