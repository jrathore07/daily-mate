
package com.dailyMate.daily_mate_backend;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
public class ServerController {

    @GetMapping("/api/status")
    public String getStatus() {
        return "DailyMate Backend is Running Successfully!";
    }
}
