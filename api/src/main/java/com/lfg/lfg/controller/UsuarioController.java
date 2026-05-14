package com.lfg.lfg.controller;

import com.lfg.lfg.models.User;
import com.lfg.lfg.security.JwtUtil;
import com.lfg.lfg.services.UserService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.web.bind.annotation.*;

import java.util.Map;
import java.util.Optional;

@RestController
@RequestMapping("/api/usuarios")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class UsuarioController {

    private final UserService userService;
    private final PasswordEncoder encoder;
    private final JwtUtil jwtUtil;

    @PostMapping("/registro")
    public ResponseEntity<?> registrar(@RequestBody User user) {
        System.out.println(">>> [REGISTRO] Intentando registrar: " + user.getEmail());
        
        try {
            if (userService.findByEmail(user.getEmail()).isPresent()) {
                return ResponseEntity.badRequest().body(Map.of("error", "El email ya está en uso"));
            }
            
            user.setPassword(encoder.encode(user.getPassword()));
            if (user.getHonor() == null) user.setHonor(5.0);
            
            User savedUser = userService.save(user);
            System.out.println(">>> [REGISTRO] Usuario guardado en DB con ID: " + savedUser.getId());
            
            String token = jwtUtil.generateAccessToken(user.getEmail());
            String refresh = jwtUtil.generateRefreshToken(user.getEmail());
            
            savedUser.setPassword(null);
            
            return ResponseEntity.ok(Map.of(
                "mensaje", "Usuario registrado con éxito",
                "accessToken", token,
                "refreshToken", refresh,
                "user", savedUser
            ));
        } catch (Exception e) {
            System.err.println(">>> [REGISTRO] Error crítico en base de datos: " + e.getMessage());
            e.printStackTrace();
            return ResponseEntity.status(500).body(Map.of(
                "error", "Fallo de conexión con la base de datos (MongoDB Atlas)",
                "detalle", e.getMessage()
            ));
        }
    }

    @GetMapping("/{id}")
    public ResponseEntity<?> getById(@PathVariable String id) {
        return userService.findById(id)
            .map(user -> {
                user.setPassword(null);
                return ResponseEntity.ok(user);
            })
            .orElse(ResponseEntity.notFound().build());
    }

    @PostMapping("/login")
    public ResponseEntity<?> login(@RequestBody Map<String, String> credenciales) {
        String email = credenciales.get("email");
        String password = credenciales.get("password");
        
        Optional<User> userBD = userService.findByEmail(email);
        if (userBD.isPresent() && encoder.matches(password, userBD.get().getPassword())) {
            String token = jwtUtil.generateAccessToken(email);
            String refresh = jwtUtil.generateRefreshToken(email);
            
            User user = userBD.get();
            user.setPassword(null); // No enviar la contraseña al cliente
            
            return ResponseEntity.ok(Map.of(
                "accessToken", token,
                "refreshToken", refresh,
                "user", user
            ));
        }
        return ResponseEntity.status(401).body(Map.of("error", "Credenciales incorrectas"));
    }

    @PostMapping("/refresh")
    public ResponseEntity<?> refresh(@RequestHeader("Authorization") String token) {
        if (token != null && token.startsWith("Bearer ")) {
            String refreshToken = token.substring(7);
            if (jwtUtil.validateRefreshToken(refreshToken)) {
                String email = jwtUtil.extractUsernameFromRefreshToken(refreshToken);
                String newAccessToken = jwtUtil.generateAccessToken(email);
                return ResponseEntity.ok(Map.of("accessToken", newAccessToken));
            }
        }
        return ResponseEntity.status(401).body(Map.of("error", "Refresh token inválido"));
    }

    @GetMapping("/me")
    public ResponseEntity<?> getMe(@RequestHeader("Authorization") String token) {
        if (token != null && token.startsWith("Bearer ")) {
            String jwt = token.substring(7);
            String email = jwtUtil.extractUsername(jwt);
            return userService.findByEmail(email)
                .map(user -> {
                    user.setPassword(null);
                    return ResponseEntity.ok(user);
                })
                .orElse(ResponseEntity.notFound().build());
        }
        return ResponseEntity.status(401).build();
    }

    @PutMapping("/{id}")
    public ResponseEntity<?> updateProfile(@PathVariable String id, @RequestBody User updatedUser) {
        try {
            User user = userService.updateProfile(id, updatedUser);
            user.setPassword(null);
            return ResponseEntity.ok(user);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }

    @PostMapping("/{id}/voto")
    public ResponseEntity<?> voteUser(@PathVariable String id, @RequestBody Map<String, Double> payload) {
        try {
            double value = payload.getOrDefault("value", 0.0);
            User user = userService.voteUser(id, value);
            user.setPassword(null);
            return ResponseEntity.ok(user);
        } catch (Exception e) {
            return ResponseEntity.badRequest().body(Map.of("error", e.getMessage()));
        }
    }
}
