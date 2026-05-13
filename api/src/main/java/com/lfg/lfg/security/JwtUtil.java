package com.lfg.lfg.security;

import io.jsonwebtoken.Jwts;
import io.jsonwebtoken.security.Keys;
import org.springframework.stereotype.Component;

import java.security.Key;
import java.util.Date;

@Component
public class JwtUtil {
    private static final String SECRET_WORD = "LFG_App_Project_Gaming_Secret_Key_2024_JWT_Access";
    private static final String REFRESH_WORD = "LFG_App_Project_Gaming_Secret_Key_2024_JWT_Refresh";
    
    private static final Key SECRET_KEY = Keys.hmacShaKeyFor(SECRET_WORD.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    private static final Key REFRESH_SECRET_KEY = Keys.hmacShaKeyFor(REFRESH_WORD.getBytes(java.nio.charset.StandardCharsets.UTF_8));
    
    private final long expirationTime = 3600000; // 1 hour
    private final long refreshExpirationTime = 2592000000L; // 30 days

    public String generateAccessToken(String username) {
        return Jwts.builder()
                .setSubject(username)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + expirationTime))
                .signWith(SECRET_KEY)
                .compact();
    }

    public String generateRefreshToken(String username) {
        return Jwts.builder()
                .setSubject(username)
                .setIssuedAt(new Date())
                .setExpiration(new Date(System.currentTimeMillis() + refreshExpirationTime))
                .signWith(REFRESH_SECRET_KEY)
                .compact();
    }

    public String extractUsername(String token) {
        return Jwts.parserBuilder().setSigningKey(SECRET_KEY).build().parseClaimsJws(token).getBody().getSubject();
    }

    public String extractUsernameFromRefreshToken(String token) {
        return Jwts.parserBuilder().setSigningKey(REFRESH_SECRET_KEY).build().parseClaimsJws(token).getBody().getSubject();
    }

    public Boolean validateToken(String token) {
        try {
            Jwts.parserBuilder().setSigningKey(SECRET_KEY).build().parseClaimsJws(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }

    public Boolean validateRefreshToken(String token) {
        try {
            Jwts.parserBuilder().setSigningKey(REFRESH_SECRET_KEY).build().parseClaimsJws(token);
            return true;
        } catch (Exception e) {
            return false;
        }
    }
}
