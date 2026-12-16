package com.dailyMate.daily_mate_backend.service;

import com.dailyMate.daily_mate_backend.entity.Task;
import com.dailyMate.daily_mate_backend.repository.TaskRepository;
import org.springframework.stereotype.Service;

import java.time.LocalDateTime;
import java.util.List;

@Service
public class TaskService {

    private final TaskRepository taskRepository;

    public TaskService(TaskRepository taskRepository) {
        this.taskRepository = taskRepository;
    }

    // Get all tasks for a device
    public List<Task> getAllTasks(String deviceId) {
        return taskRepository.findByDeviceIdOrderByCreatedAtDesc(deviceId);
    }

    // Get completed tasks for a device
    public List<Task> getCompletedTasks(String deviceId) {
        return taskRepository.findByDeviceIdAndCompletedTrueOrderByCompletedAtDesc(deviceId);
    }

    // Add task for a device
    public Task addTask(String title, String deviceId) {
        Task task = new Task(title);
        task.setDeviceId(deviceId);
        return taskRepository.save(task);
    }

    // Complete only this device's task
    public Task completeTask(Long id, String deviceId) {
        Task task = taskRepository.findByIdAndDeviceId(id, deviceId)
                .orElseThrow(() -> new RuntimeException("Task not found"));

        task.setCompleted(true);
        task.setCompletedAt(LocalDateTime.now());

        return taskRepository.save(task);
    }

    public Task uncompleteTask(Long id, String deviceId) {
    Task task = taskRepository.findByIdAndDeviceId(id, deviceId)
            .orElseThrow(() -> new RuntimeException("Task not found"));

    task.setCompleted(false);
    task.setCompletedAt(null);

    return taskRepository.save(task);
}

    // Delete only this device's task
    public void deleteTask(Long id, String deviceId) {
        Task task = taskRepository.findByIdAndDeviceId(id, deviceId)
                .orElseThrow(() -> new RuntimeException("Task not found"));

        taskRepository.delete(task);
    }
}