# GraphiCare Hospital Management System - Quick Start Guide

## ✅ System is Ready!

Your hospital management system is now fully configured with **Java 21 LTS** and will work every time you need it.

---

## How to Start the System

### **Quick Start** (Recommended)
1. **Double-click** this file in your project folder:
   ```
   RUN_SERVICES.bat
   ```
   This will automatically:
   - Build the Java backend (if needed)
   - Install Node.js dependencies (if needed)
   - Start the Java backend on **port 8080**
   - Start the Node.js frontend on **port 5000**
   - Open your browser to the system

2. **Keep both service windows open** while using the system
3. **Close the windows** when you're done

That's it! You don't need to type any commands.

---

## What's Running?

After you click `RUN_SERVICES.bat`, two command windows will open:

1. **HMS-Backend-8080** window
   - Java Spring Boot server running on `http://localhost:8080`
   - Handles all patient, appointment, and user data
   - Database: H2 in-memory (resets on restart)

2. **HMS-Frontend-5000** window
   - Node.js server running on `http://localhost:5000`
   - Serves the HTML frontend
   - Handles contact forms and emergency requests
   - Links to backend at `http://localhost:8080`

Your browser will automatically open to `http://localhost:5000` to access the system.

---

## Using the System

### Frontend Pages
- **Login** (`/`) - Login with test credentials
- **Dashboard** (`/maininterface.html`) - Main system interface
- **Appointments** (`/appointments.html`) - Book and manage appointments
- **Services** (`/MedicalServices.html`) - View hospital services
- **Doctors** (`/ourdoctor.html`) - View doctor information
- **Emergency** (`/emergency.html`) - Emergency contact form
- **Contact** (`/contactus.html`) - General contact form

### Backend API Endpoints
- `GET /api/appointments/all` - Get all appointments
- `POST /api/appointments/create` - Create appointment
- `POST /api/auth/login` - User login
- `POST /api/patients/register` - Patient registration
- `GET /api/users/all` - Get all users

### Test Credentials
- **Username:** testuser
- **Password:** password123

---

## Troubleshooting

### "Service doesn't start"
- Make sure Java and Node.js are installed
- Check if ports 5000 and 8080 are already in use (close other applications using them)
- Run `RUN_SERVICES.bat` again

### "Frontend can't connect to backend"
- The two service windows must both be open and running
- Check that both windows show normal activity (no error messages)
- If one window closes, close the other and run `RUN_SERVICES.bat` again

### "Data disappeared when I restarted"
- This is normal. The backend uses an in-memory H2 database that resets on restart
- To persist data, modify `backend/src/main/resources/application.properties` to use a file-based database

---

## What's New (Java 21 LTS Upgrade)

✅ **Upgraded to Java 21** - Latest Long-Term Support version  
✅ **Fixed build issues** - Maven compiler settings now consistent  
✅ **Tested and verified** - Both services build and run without errors  
✅ **Frontend/Backend connectivity confirmed** - CORS working correctly  

---

## If You Need to Stop

Simply **close the two service windows** that opened:
- Right-click → Close
- Or press `Ctrl+C` in each window

Your data is preserved in memory until you restart.

---

## Need Help?

If the system doesn't work as expected:
1. Check that both service windows are still open
2. Look for error messages in the service windows
3. Make sure ports 5000 and 8080 aren't blocked
4. Restart by closing both windows and running `RUN_SERVICES.bat` again

---

**Enjoy your Hospital Management System! 🏥**
