
package com.dailyMate.daily_mate_backend.repository;

import com.dailyMate.daily_mate_backend.entity.Task;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;

@Repository
public interface TaskRepository extends JpaRepository<Task, Long> {

}
