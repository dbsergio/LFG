package com.lfg.lfg.models;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

import java.util.List;
import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Document(collection = "users")
public class User {
    @Id
    private String id;
    private String username;
    private String email;
    private String password;
    private String bio;
    private Double honor;
    private Integer matchesPlayed;
    private Integer positiveVotes;
    private List<String> personalityTags;
    private Map<String, String> socialAccounts; // Key: "Steam", "Discord", etc. Value: username
    private Map<String, String> gameRanks; // Key: "Valorant", Value: "Platinum III"
}
