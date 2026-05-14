package com.lfg.lfg.models;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;
import org.springframework.data.annotation.Id;
import org.springframework.data.mongodb.core.mapping.Document;

import java.util.List;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
@Document(collection = "matches")
public class Match {
    @Id
    private String id;
    private String creatorId;
    private String game;
    private String description;
    private List<String> tags; // e.g., ["CHILL", "MIC ON", "PLATINUM"]
    private List<String> participantIds; // List of user IDs in the match
    private int maxPlayers;
    private boolean active;
    private String status = "OPEN"; // OPEN, FINISHED
    private List<String> votedBy; // IDs of users who have already voted in this match

    public int getCurrentPlayers() {
        return participantIds != null ? participantIds.size() : 0;
    }
}
