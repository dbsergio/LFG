package com.lfg.lfg.services;

import com.lfg.lfg.models.User;
import com.lfg.lfg.repositories.UserRepository;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.Optional;

@Service
@RequiredArgsConstructor
public class UserService {

    private final UserRepository userRepository;

    public User save(User user) {
        // Default values for new users
        if (user.getHonor() == null) user.setHonor(5.0);
        return userRepository.save(user);
    }

    public Optional<User> findByEmail(String email) {
        return userRepository.findByEmail(email);
    }

    public Optional<User> findById(String id) {
        return userRepository.findById(id);
    }

    public User updateProfile(String id, User updatedUser) {
        return userRepository.findById(id).map(user -> {
            user.setBio(updatedUser.getBio());
            user.setPersonalityTags(updatedUser.getPersonalityTags());
            user.setSocialAccounts(updatedUser.getSocialAccounts());
            user.setGameRanks(updatedUser.getGameRanks());
            return userRepository.save(user);
        }).orElseThrow(() -> new RuntimeException("User not found"));
    }

    public User voteUser(String id, double value) {
        return userRepository.findById(id).map(user -> {
            double currentHonor = user.getHonor() != null ? user.getHonor() : 5.0;
            user.setHonor(currentHonor + value);
            return userRepository.save(user);
        }).orElseThrow(() -> new RuntimeException("User not found"));
    }
}
