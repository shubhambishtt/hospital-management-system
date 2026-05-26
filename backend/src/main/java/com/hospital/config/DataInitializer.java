package com.hospital.config;

import com.hospital.model.User;
import com.hospital.repository.UserRepository;
import org.springframework.beans.factory.annotation.Autowired;
import org.springframework.boot.CommandLineRunner;
import org.springframework.stereotype.Component;

@Component
public class DataInitializer implements CommandLineRunner {

    @Autowired
    private UserRepository userRepository;

    @Override
    public void run(String... args) throws Exception {
        if (userRepository.findByUsername("admin@graphicare.com").isEmpty()) {
            User admin = new User();
            admin.setUsername("admin@graphicare.com");
            admin.setPassword("admin123"); 
            userRepository.save(admin);
            System.out.println("[Spring] Initial Admin user created: admin@graphicare.com / admin123");
        }
    }
}
