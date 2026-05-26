package com.hospital.model;

import jakarta.persistence.*;
import lombok.Data;

@Entity
@Table(name = "appointments")
@Data
public class Appointment {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private Long id;

    private String fullName;
    private String email;
    private String phoneNumber;
    private String doctor;
    private String date;
    private String time;
    
    @Column(length = 1000)
    private String description;

    @Column(length = 20)
    private String status = "SCHEDULED";

    @ManyToOne
    @JoinColumn(name = "patient_id")
    private Patient patient;
}
