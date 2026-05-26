package com.hospital.controller;

import com.hospital.model.Patient;
import com.hospital.model.User;
import com.hospital.repository.PatientRepository;
import com.hospital.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.HashMap;
import java.util.Map;
import java.util.Optional;

@CrossOrigin(origins = "*") // ✅ FIX CORS
@RestController
@RequestMapping("/api/auth")
public class AuthController {

    @Autowired
    private UserRepository userRepository;

    @Autowired
    private PatientRepository patientRepository;

    // ✅ REGISTER
    @PostMapping("/register")
    public ResponseEntity<?> register(@RequestBody Map<String, Object> payload) {
        try {
            String email = (String) payload.get("email");
            String password = (String) payload.get("password");

            if (email == null || password == null || email.isEmpty() || password.isEmpty()) {
                return ResponseEntity.badRequest().body("Email and password are required");
            }

            if (userRepository.findByUsername(email).isPresent()) {
                return ResponseEntity.badRequest().body("User already exists");
            }

            // Create User
            User user = new User();
            user.setUsername(email); // using email as username
            user.setPassword(password); // ⚠️ In real apps, hash password!
            user.setRole("PATIENT");
            userRepository.save(user);

            // Create Patient
            Patient patient = new Patient();
            patient.setUser(user);
            patient.setFirstName((String) payload.get("firstName"));
            patient.setLastName((String) payload.get("lastName"));
            patient.setDob((String) payload.get("dob"));
            patient.setMaritalStatus((String) payload.get("maritalStatus"));
            patient.setEmail(email);
            patient.setContactNumber((String) payload.get("contactNumber"));
            patient.setState((String) payload.get("state"));
            patient.setDistrict((String) payload.get("district"));
            patient.setPincode((String) payload.get("pincode"));
            patient.setGender((String) payload.get("gender"));
            patientRepository.save(patient);

            Map<String, Object> response = new HashMap<>();
            response.put("message", "Registration successful");
            response.put("userId", user.getId());

            return ResponseEntity.ok(response);

        } catch (Exception e) {
            return ResponseEntity.status(500).body("Registration failed: " + e.getMessage());
        }
    }

    // ✅ LOGIN
    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> payload) {
        try {
            String email = payload.get("email");   // ✅ FIXED
            String password = payload.get("password");

            if (email == null || password == null || email.isEmpty() || password.isEmpty()) {
                return ResponseEntity.badRequest().body("Email and password are required");
            }

            Optional<User> userOpt = userRepository.findByUsername(email);

            if (userOpt.isPresent() && userOpt.get().getPassword().equals(password)) {
                Map<String, Object> response = new HashMap<>();
                response.put("message", "Login successful");
                response.put("userId", userOpt.get().getId());
                response.put("username", userOpt.get().getUsername());
                response.put("role", userOpt.get().getRole());

                return ResponseEntity.ok(response);
            }

            return ResponseEntity.status(401).body("Invalid credentials");

        } catch (Exception e) {
            return ResponseEntity.status(500).body("Login failed: " + e.getMessage());
        }
    }
}