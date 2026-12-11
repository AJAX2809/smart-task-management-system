package com.smarttaskmanagement;

import org.springframework.boot.SpringApplication;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.data.mongodb.config.EnableMongoAuditing;

@SpringBootApplication
@EnableMongoAuditing
public class SmartTaskManagementApplication {

    public static void main(String[] args) {
        SpringApplication.run(SmartTaskManagementApplication.class, args);
    }
}
