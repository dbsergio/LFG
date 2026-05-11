package com.lfg.lfg.controllers;

import com.lfg.lfg.models.User;
import com.lfg.lfg.services.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

@RestController
@RequestMapping("/api/users")
@RequiredArgsConstructor
public class UserController {

    private final UserService userService;

    @GetMapping("/{id}")
    public ResponseEntity<User> getProfile(@PathVariable String id) {
        return userService.findById(id)
                .map(ResponseEntity::ok)
                .orElse(ResponseEntity.notFound().build());
    }

    @PutMapping("/{id}")
    public ResponseEntity<User> updateProfile(@PathVariable String id, @RequestBody User user) {
        try {
            return ResponseEntity.ok(userService.updateProfile(id, user));
        } catch (Exception e) {
            return ResponseEntity.notFound().build();
        }
    }
}
