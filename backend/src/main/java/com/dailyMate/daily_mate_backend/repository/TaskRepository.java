package com.dailyMate.daily_mate_backend.repository;

import com.dailyMate.daily_mate_backend.entity.Task;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
public interface TaskRepository extends JpaRepository<Task, Long> {

    // Get tasks belonging to one device
    List<Task> findByDeviceIdOrderByCreatedAtDesc(String deviceId);

    // Get completed tasks belonging to one device
    List<Task> findByDeviceIdAndCompletedTrueOrderByCompletedAtDesc(String deviceId);

    // Find a task only if it belongs to the requesting device
    Optional<Task> findByIdAndDeviceId(Long id, String deviceId);
}