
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

    // Get all tasks
    public List<Task> getAllTasks() {
        return taskRepository.findAll();
    }

    public List<Task> getCompletedTasks() {
    return taskRepository.findByCompletedTrueOrderByCompletedAtDesc();
}

    // Add new task
    public Task addTask(String title) {
        Task task = new Task(title);
        return taskRepository.save(task);
    }

    // Mark task as completed
    public Task completeTask(Long id) {

        Task task = taskRepository.findById(id)
                .orElseThrow(() ->
                        new RuntimeException("Task not found"));

        task.setCompleted(true);
        task.setCompletedAt(LocalDateTime.now());

        return taskRepository.save(task);
    }

    // Delete task
    public void deleteTask(Long id) {
        taskRepository.deleteById(id);
    }
}
