package com.dailyMate.daily_mate_backend.controller;

import com.dailyMate.daily_mate_backend.entity.Task;
import com.dailyMate.daily_mate_backend.service.TaskService;
import org.springframework.web.bind.annotation.*;

import java.util.List;

@RestController
@RequestMapping("/api/tasks")
@CrossOrigin(origins = "*")
public class TaskController {

    private final TaskService taskService;

    public TaskController(TaskService taskService) {
        this.taskService = taskService;
    }

    @GetMapping
    public List<Task> getAllTasks(
            @RequestHeader("X-Device-Id") String deviceId) {
        return taskService.getAllTasks(deviceId);
    }

    @GetMapping("/history")
    public List<Task> getCompletedTasks(
            @RequestHeader("X-Device-Id") String deviceId) {
        return taskService.getCompletedTasks(deviceId);
    }

    @PostMapping
    public Task addTask(
            @RequestBody Task task,
            @RequestHeader("X-Device-Id") String deviceId) {
        return taskService.addTask(task.getTitle(), deviceId);
    }

    @PutMapping("/{id}/complete")
    public Task completeTask(
            @PathVariable Long id,
            @RequestHeader("X-Device-Id") String deviceId) {
        return taskService.completeTask(id, deviceId);
    }

    @PutMapping("/{id}/uncomplete")
public Task uncompleteTask(
        @PathVariable Long id,
        @RequestHeader("X-Device-Id") String deviceId) {
    return taskService.uncompleteTask(id, deviceId);
}

    @DeleteMapping("/{id}")
    public String deleteTask(
            @PathVariable Long id,
            @RequestHeader("X-Device-Id") String deviceId) {
        taskService.deleteTask(id, deviceId);
        return "Task deleted successfully!";
    }
}