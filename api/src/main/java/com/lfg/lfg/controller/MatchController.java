package com.lfg.lfg.controller;

import com.lfg.lfg.models.Match;
import com.lfg.lfg.services.MatchService;
import lombok.RequiredArgsConstructor;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/matches")
@RequiredArgsConstructor
@CrossOrigin(origins = "*")
public class MatchController {

    private final MatchService matchService;

    @GetMapping
    public ResponseEntity<List<Match>> getAllMatches(@RequestParam(required = false) String game) {
        if (game != null && !game.isEmpty()) {
            return ResponseEntity.ok(matchService.findByGame(game));
        }
        return ResponseEntity.ok(matchService.findAllActive());
    }

    @PostMapping
    public ResponseEntity<Match> createMatch(@RequestBody Match match) {
        return ResponseEntity.ok(matchService.createMatch(match));
    }

    @PostMapping("/{id}/join")
    public ResponseEntity<Match> joinMatch(@PathVariable String id, @RequestParam String userId) {
        return ResponseEntity.ok(matchService.joinMatch(id, userId));
    }

    @DeleteMapping("/{id}")
    public ResponseEntity<Void> deleteMatch(@PathVariable String id) {
        matchService.deleteMatch(id);
        return ResponseEntity.noContent().build();
    }

    @GetMapping("/user/{userId}")
    public ResponseEntity<List<Match>> getUserHistory(@PathVariable String userId) {
        return ResponseEntity.ok(matchService.getMatchHistory(userId));
    }

    @PutMapping("/{id}/finish")
    public ResponseEntity<Match> finishMatch(@PathVariable String id) {
        return ResponseEntity.ok(matchService.finishMatch(id));
    }
}
