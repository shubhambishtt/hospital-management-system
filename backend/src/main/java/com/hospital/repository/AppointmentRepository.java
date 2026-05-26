package com.hospital.repository;

import com.hospital.model.Appointment;
import com.hospital.model.Patient;
import org.springframework.data.jpa.repository.JpaRepository;
import java.util.List;

public interface AppointmentRepository extends JpaRepository<Appointment, Long> {
    List<Appointment> findByPatient(Patient patient);
    List<Appointment> findByDoctorAndDate(String doctor, String date);
    List<Appointment> findByEmail(String email);
}
