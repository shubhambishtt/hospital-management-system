package com.hospital.controller;

import com.hospital.model.Appointment;
import com.hospital.repository.AppointmentRepository;
import com.hospital.repository.PatientRepository;
import com.hospital.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;

@RestController
@RequestMapping("/api/appointments")
public class AppointmentController {

    @Autowired
    private AppointmentRepository appointmentRepository;

    @Autowired
    private PatientRepository patientRepository;

    @Autowired
    private UserRepository userRepository;

    @PostMapping("/book")
    public ResponseEntity<?> book(@RequestBody Map<String, Object> payload) {
        try {
            // Find existing patient by email/username
            String email = (String) payload.get("email");
            
            if (email == null || email.isEmpty()) {
                return ResponseEntity.badRequest().body("Email is required");
            }
            
            Appointment appointment = new Appointment();
            appointment.setFullName((String) payload.get("fullName"));
            appointment.setEmail(email);
            appointment.setPhoneNumber((String) payload.get("phoneNumber"));
            appointment.setDoctor((String) payload.get("doctor"));
            appointment.setDate((String) payload.get("date"));
            appointment.setTime((String) payload.get("time"));
            appointment.setDescription((String) payload.get("description"));

            // Optional: linking to existing patient record
            userRepository.findByUsername(email).ifPresent(user -> {
                patientRepository.findByUser(user).ifPresent(appointment::setPatient);
            });

            // Patients directly schedule appointments; mark as SCHEDULED
            appointment.setStatus("SCHEDULED");
            appointmentRepository.save(appointment);

            Map<String, Object> response = new HashMap<>();
            response.put("message", "Appointment booked successfully");
            response.put("appointmentId", appointment.getId());
            return ResponseEntity.ok(response);
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Error booking appointment: " + e.getMessage());
        }
    }

    @GetMapping("/all")
    public ResponseEntity<?> getAll() {
        return ResponseEntity.ok(appointmentRepository.findAll());
    }

    @GetMapping("/list/{email}")
    public ResponseEntity<?> list(@PathVariable String email) {
        var appointments = appointmentRepository.findByEmail(email);
        if (!appointments.isEmpty()) {
            return ResponseEntity.ok(appointments);
        }

        return userRepository.findByUsername(email)
                .flatMap(user -> patientRepository.findByUser(user))
                .map(patient -> ResponseEntity.ok(appointmentRepository.findByPatient(patient)))
                .orElseGet(() -> ResponseEntity.ok(java.util.Collections.emptyList()));
    }

    @PostMapping("/status")
    public ResponseEntity<?> updateStatus(@RequestBody Map<String, String> payload) {
        // Status changes via this endpoint are disabled. Appointments are scheduled by patients only.
        return ResponseEntity.status(403).body(Map.of("message", "Status updates are not allowed"));
    }

    @GetMapping("/slots")
    public ResponseEntity<?> getAvailableSlots(@RequestParam String doctor, @RequestParam String date) {
        try {
            // Define clinic working slots (30-minute increments)
            String[] allSlots = new String[]{"09:00","09:30","10:00","10:30","11:00","11:30","12:00","12:30","14:00","14:30","15:00","15:30","16:00","16:30"};

            var booked = appointmentRepository.findByDoctorAndDate(doctor, date);
            java.util.Set<String> taken = new java.util.HashSet<>();
            for (var a : booked) {
                if (a.getTime() != null) taken.add(a.getTime());
            }

            java.util.List<String> available = new java.util.ArrayList<>();
            for (String s : allSlots) if (!taken.contains(s)) available.add(s);

            return ResponseEntity.ok(available);
        } catch (Exception e) {
            return ResponseEntity.status(500).body("Error fetching slots: " + e.getMessage());
        }
    }
}
