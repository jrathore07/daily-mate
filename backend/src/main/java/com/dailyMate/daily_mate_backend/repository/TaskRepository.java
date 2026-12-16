
package com.dailyMate.daily_mate_backend.repository;

import com.dailyMate.daily_mate_backend.entity.Task;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

import java.util.List;

@Repository
public interface TaskRepository extends JpaRepository<Task, Long> {

    // Get completed tasks, newest completion first
    List<Task> findByCompletedTrueOrderByCompletedAtDesc();

}
