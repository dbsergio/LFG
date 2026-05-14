package com.lfg.lfg.models;

import lombok.AllArgsConstructor;
import lombok.Builder;
import lombok.Data;
import lombok.NoArgsConstructor;

import java.util.List;
import java.util.Map;

@Data
@Builder
@NoArgsConstructor
@AllArgsConstructor
public class ChatRoomDTO {
    private String id;
    private String roomName;
    private List<String> participants;
    private Map<String, String> participantNames; 
    
    private String matchId;
    private String matchCreatorId;
}
