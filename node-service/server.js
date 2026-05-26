const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const fs = require('fs');
const path = require('path');

const app = express();
const PORT = 5000;
const DB_PATH = path.join(__dirname, '../database/node_data.json');

// Ensure database file exists
if (!fs.existsSync(DB_PATH)) {
    fs.writeFileSync(DB_PATH, JSON.stringify({ contacts: [], emergencies: [], appointments: [] }, null, 2));
}

app.use(cors());
app.use(bodyParser.json());
app.use(express.static(path.join(__dirname, '../frontend')));

// API: Handle Contact Form submission
app.post('/api/contact', (req, res) => {
    const { name, email, subject, message } = req.body;
    
    if (!name || !email || !message) {
        return res.status(400).json({ error: 'Missing required fields' });
    }

    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        const newContact = { id: Date.now(), name, email, subject, message, timestamp: new Date() };
        db.contacts.push(newContact);
        fs.writeFileSync(DB_PATH, JSON.stringify(db, null, 2));
        
        console.log(`[NodeJS] Contact message from: ${name}`);
        res.status(200).json({ message: 'Contact request received successfully' });
    } catch (err) {
        res.status(500).json({ error: 'Failed to save contact request' });
    }
});

// API: Get all reviews (merged with contacts for demo)
app.get('/api/reviews', (req, res) => {
    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        res.status(200).json(db.contacts); // Using contacts as testimonials for demo
    } catch (err) {
        res.status(500).json([]);
    }
});

// API: Handle Emergency SOS Alerts
app.post('/api/sos', (req, res) => {
    const { user, location } = req.body;
    
    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        const newSOS = { id: Date.now(), user, location, timestamp: new Date() };
        db.emergencies.push(newSOS);
        fs.writeFileSync(DB_PATH, JSON.stringify(db, null, 2));
        
        console.warn(`[NodeJS] SOS ALERT from ${user}`);
        res.status(200).json({ message: 'SOS Alert Received' });
    } catch (err) {
        res.status(500).json({ error: 'Failed to process SOS' });
    }
});

// API: Handle Appointment Booking
app.post('/api/appointments/book', (req, res) => {
    const { fullName, email, phoneNumber, doctor, date, time, description } = req.body;
    
    if (!fullName || !email || !phoneNumber || !doctor || !date || !time) {
        return res.status(400).json({ error: 'Missing required fields' });
    }

    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        const newAppointment = { 
            id: Date.now(), 
            fullName, 
            email, 
            phoneNumber, 
            doctor, 
            date, 
            time, 
            description,
            status: 'PENDING',
            timestamp: new Date() 
        };
        db.appointments.push(newAppointment);
        fs.writeFileSync(DB_PATH, JSON.stringify(db, null, 2));
        
        console.log(`[NodeJS] Appointment booked: ${fullName} with ${doctor}`);
        res.status(200).json({ 
            message: 'Appointment booked successfully', 
            appointmentId: newAppointment.id 
        });
    } catch (err) {
        console.error('Error booking appointment:', err);
        res.status(500).json({ error: 'Failed to book appointment' });
    }
});

// API: Get appointments by email
app.get('/api/appointments/list/:email', (req, res) => {
    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        const userAppointments = db.appointments.filter(apt => apt.email === req.params.email);
        res.status(200).json(userAppointments);
    } catch (err) {
        res.status(500).json([]);
    }
});

// API: Get all appointments
app.get('/api/appointments/all', (req, res) => {
    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        res.status(200).json(db.appointments || []);
    } catch (err) {
        res.status(500).json([]);
    }
});

// API: Update appointment status
app.post('/api/appointments/status', (req, res) => {
    const { id, status } = req.body;
    
    if (!id || !status) {
        return res.status(400).json({ error: 'Missing required fields' });
    }

    try {
        const db = JSON.parse(fs.readFileSync(DB_PATH));
        const appointment = db.appointments.find(apt => apt.id === parseInt(id));
        
        if (!appointment) {
            return res.status(404).json({ error: 'Appointment not found' });
        }
        
        appointment.status = status;
        fs.writeFileSync(DB_PATH, JSON.stringify(db, null, 2));
        
        res.status(200).json({ message: 'Appointment status updated successfully' });
    } catch (err) {
        res.status(500).json({ error: 'Failed to update appointment status' });
    }
});

app.listen(PORT, () => {
    console.log(`[NodeJS] Supplementary Service running at http://localhost:${PORT}`);
});
