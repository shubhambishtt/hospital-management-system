# Hospital Management System - Quick Start

## 🚀 One-Click Launch

**Double-click `START_HMS.bat`** in your project folder to automatically:
- Install/update Node.js dependencies
- Start Spring Boot backend (port 8080)
- Start Node.js frontend server (port 5000)
- Open your browser to `http://localhost:5000/index.html`

That's it! Your full hospital management system will be running.

## 📋 System Overview

- **Frontend**: http://localhost:5000 (served by Node.js)
- **Backend API**: http://localhost:8080 (Spring Boot + H2 Database)
- **Database**: H2 file database (`./data/testdb`)

## 🔧 Manual Startup (if needed)

If the batch file doesn't work:

1. **Start with PowerShell helper**:
   ```powershell
   cd "e:\HOSPITAL MANAGEMENT SYSTEM"
   .\START_HMS.ps1
   ```

2. **Start Backend manually**:
   ```powershell
   cd backend
   $env:JAVA_HOME = 'C:\Program Files\Java\jdk-26'
   .\mvnw spring-boot:run
   ```

   If your JDK is installed in a different folder, use that path instead.

3. **Start Frontend Server**:
   ```powershell
   cd node-service
   npm install
   npm start
   ```

3. **Open Browser**: http://localhost:5000/index.html

## ✨ Features

- Patient Registration & Login
- Appointment Booking & Management
- Contact Forms & Emergency SOS
- Patient Reviews/Testimonials
- Admin Dashboard for appointment management

## 🛠️ Development

- **H2 Console**: http://localhost:8080/h2-console
  - JDBC URL: `jdbc:h2:file:./data/testdb`
  - Username: `sa`
  - Password: (leave empty)

## Database Configuration

### H2 Database Console
- URL: `http://localhost:8080/h2-console`
- Driver: `org.h2.Driver`
- JDBC URL: `jdbc:h2:file:./data/testdb`
- Username: `sa`
- Password: (leave blank)

### Sample Admin Account
- Email: `admin@graphicare.com`
- Password: `admin123`

## Available API Endpoints

### Authentication (Backend)
- `POST /api/auth/register` - Register new patient
- `POST /api/auth/login` - User login

### Appointments (Backend)
- `POST /api/appointments/book` - Book an appointment
- `GET /api/appointments/list/{email}` - View user appointments
- `GET /api/appointments/all` - Get all appointments
- `POST /api/appointments/status` - Update appointment status

### Contact & Emergency (Node Service)
- `POST /api/contact` - Submit contact form
- `POST /api/emergency` - Report emergency

## System Architecture

```
┌─────────────────────────────────────────────────────┐
│          Hospital Management System                 │
├─────────────────────────────────────────────────────┤
│  Frontend (Port 3000)                               │
│  • index.html - Homepage                            │
│  • appointments.html - Book appointments             │
│  • login.html - Authentication                       │
│  • contactus.html - Contact form                     │
├─────────────────────────────────────────────────────┤
│  Node.js Backend (Port 5000)                        │
│  • Express.js server                                │
│  • Contact form handling                            │
│  • Emergency request processing                     │
│  • JSON data storage                                │
├─────────────────────────────────────────────────────┤
│  Spring Boot Backend (Port 8080)                    │
│  • REST API                                         │
│  • H2 Database (./data/testdb)                      │
│  • Authentication                                   │
│  • Appointment management                           │
│  • Patient records                                  │
└─────────────────────────────────────────────────────┘
```

## Java 26 Compatibility Notes

Your system uses **Java 26**, which has some compatibility issues with Maven's compiler plugin. 

### If Backend Doesn't Compile:

#### Solution 1: Use a Pre-Compiled JAR
Skip Maven compilation and use a pre-built JAR if available in `backend/target/`.

#### Solution 2: Use the installed JDK
Most systems can run the backend with the installed JDK 26 path:
```powershell
$env:JAVA_HOME = 'C:\Program Files\Java\jdk-26'
.\mvnw spring-boot:run
```

#### Solution 3: Use Docker
Build a Docker image that handles Java compatibility:
```dockerfile
FROM openjdk:21-jdk
COPY backend /app/backend
WORKDIR /app/backend
CMD mvn spring-boot:run
```

## Troubleshooting

### Port Already in Use
If a port is already in use, find and kill the process:
```powershell
# Find process on port
netstat -ano | findstr :3000

# Kill process (replace PID with actual process ID)
taskkill /PID <PID> /F
```

### Services Not Starting
1. Check that Java, Node.js, and Maven are installed
2. Verify ports 3000, 5000, 8080 are available
3. Check service console windows for error messages
4. Review logs in service terminal windows

### Database Issues
1. Ensure `./data/` directory exists
2. Delete `./data/testdb.mv.db` to reset database
3. Check H2 console: `http://localhost:8080/h2-console`

### Frontend Can't Connect to Backend
1. Verify backend is running on port 8080
2. Check browser console for CORS errors (F12)
3. Verify firewall settings
4. Check backend logs for connection issues

## File Structure

```
hospital managment system/
├── frontend/                    # HTML/CSS/JS files
│   ├── index.html              # Homepage
│   ├── appointments.html        # Appointments booking
│   ├── login.html              # Authentication
│   ├── contactus.html          # Contact form
│   └── shared.js               # Common JavaScript
├── node-service/               # Express.js backend
│   ├── server.js               # Main server file
│   └── package.json            # Dependencies
├── backend/                    # Spring Boot backend
│   ├── src/
│   │   ├── main/java/com/hospital/
│   │   │   ├── HospitalApplication.java
│   │   │   ├── controller/     # REST endpoints
│   │   │   ├── model/          # Data models
│   │   │   ├── repository/     # Database access
│   │   │   └── config/         # Configuration
│   │   └── resources/
│   │       └── application.properties  # Database config
│   └── pom.xml                 # Maven configuration
├── data/                       # H2 Database files
├── RUN_ALL_SERVICES.bat        # Windows batch script
├── RUN_ALL_SERVICES.ps1        # PowerShell script
└── README.md                   # This file
```

## Development Notes

### Frontend Development
- Edit HTML/CSS files in `frontend/` directory
- Changes are live when you refresh the browser
- No build step required

### Node.js Backend Development
- Edit files in `node-service/` directory
- Restart `node server.js` to apply changes

### Spring Boot Backend Development
- Edit Java files in `backend/src/main/java/`
- Run `mvnw compile` to rebuild
- Run `mvnw spring-boot:run` to restart

## Support & Resources

- **Spring Boot Docs**: https://spring.io/projects/spring-boot
- **Express.js Docs**: https://expressjs.com
- **H2 Database**: http://www.h2database.com
- **Maven**: https://maven.apache.org

## Notes

- Admin account is created automatically on first backend startup
- H2 database stores data in `./data/testdb.mv.db`
- All services must run simultaneously for full functionality
- Frontend can work independently, but appointment features require backend
