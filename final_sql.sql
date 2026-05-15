CREATE DATABASE IF NOT EXISTS FootballManagement;
USE FootballManagement;

-- 2. Tạo bảng TEAMS (Đội bóng)
CREATE TABLE teams (
    team_id INT AUTO_INCREMENT PRIMARY KEY,
    team_name VARCHAR(100) NOT NULL,
    founded_year YEAR NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    ranking_position INT DEFAULT 0,
    CONSTRAINT chk_founded_year CHECK (founded_year < YEAR(CURDATE()))
);

-- 3. Tạo bảng COACHES (Huấn luyện viên)
CREATE TABLE coaches (
    coach_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    nationality VARCHAR(50) NOT NULL,
    experience_years INT DEFAULT 0,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES teams(team_id) ON DELETE SET NULL
);

-- 4. Tạo bảng PLAYERS (Cầu thủ)
CREATE TABLE players (
    player_id INT AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    jersey_number INT NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(12,2) NOT NULL,
    team_id INT,
    FOREIGN KEY (team_id) REFERENCES teams(team_id) ON DELETE CASCADE
);

-- 5. Tạo bảng MATCHES (Trận đấu)
CREATE TABLE matches (
    match_id INT AUTO_INCREMENT PRIMARY KEY,
    home_team_id INT,
    away_team_id INT,
    match_date DATETIME NOT NULL,
    stadium VARCHAR(100) NOT NULL,
    match_status VARCHAR(30) DEFAULT 'Scheduled',
    FOREIGN KEY (home_team_id) REFERENCES teams(team_id),
    FOREIGN KEY (away_team_id) REFERENCES teams(team_id)
);

-- 6. Tạo bảng PLAYER_STATISTICS (Thống kê)
CREATE TABLE player_statistics (
    stat_id INT AUTO_INCREMENT PRIMARY KEY,
    player_id INT,
    match_id INT,
    goals INT DEFAULT 0,
    assists INT DEFAULT 0,
    yellow_cards INT DEFAULT 0,
    rating_score DECIMAL(3,1) DEFAULT 0,
    FOREIGN KEY (player_id) REFERENCES players(player_id) ON DELETE CASCADE,
    FOREIGN KEY (match_id) REFERENCES matches(match_id) ON DELETE CASCADE
);


-- PHẦN 2: DML – INSERT, UPDATE, DELETE
-- -----------------------------------------------------------------------------

-- Câu 1: Insert dữ liệu
INSERT INTO teams (team_name, founded_year, stadium, ranking_position) VALUES
('Manchester City', 1880, 'Etihad Stadium', 1),
('Real Madrid', 1902, 'Santiago Bernabeu', 2),
('Hanoi FC', 2006, 'Hang Day Stadium', 3),
('Saigon United', 2015, 'Thong Nhat Stadium', 5),
('Thép xanh Nam Định', 1979, 'Thiên Trường Stadium', 10);

INSERT INTO coaches (full_name, nationality, experience_years, team_id) VALUES
('Pep Guardiola', 'Spanish', 15, 1),
('Carlo Ancelotti', 'Italian', 25, 2),
('Chu Đình Nghiêm', 'Vietnamese', 12, 3),
('Alexandre Polking', 'German-Brazilian', 10, 4),
('Park Hang-seo', 'Korean', 30, 5);

INSERT INTO players (full_name, jersey_number, position, salary, team_id) VALUES
('Erling Haaland', 9, 'Forward', 450000000, 1),
('Kevin De Bruyne', 17, 'Midfielder', 400000000, 1),
('Nguyễn Quang Hải', 19, 'Midfielder', 60000000, 3),
('Kylian Mbappe', 7, 'Forward', 500000000, 2),
('Nguyễn Văn Quyết', 10, 'Forward', 55000000, 3);

INSERT INTO matches (home_team_id, away_team_id, match_date, stadium, match_status) VALUES
(1, 2, '2026-05-10 19:00:00', 'Etihad Stadium', 'Finished'),
(3, 4, '2026-05-12 18:30:00', 'Hang Day Stadium', 'Finished'),
(5, 1, '2026-05-15 20:00:00', 'Thien Truong Stadium', 'Scheduled'),
(2, 3, '2026-05-20 21:00:00', 'Santiago Bernabeu', 'Scheduled'),
(4, 5, '2026-05-25 17:00:00', 'Thong Nhat Stadium', 'Scheduled');

INSERT INTO player_statistics (player_id, match_id, goals, assists, yellow_cards, rating_score) VALUES
(1, 1, 2, 1, 0, 9.5),
(4, 1, 1, 0, 1, 8.2),
(3, 2, 0, 2, 0, 8.5),
(5, 2, 3, 0, 0, 9.0),
(1, 4, 0, 0, 3, 5.0);

-- Câu 2: UPDATE & DELETE
-- Tăng 15% lương cho Forward có rating trung bình > 8.0
UPDATE players 
SET salary = salary * 1.15
WHERE position = 'Forward' 
AND player_id IN (
    SELECT player_id FROM player_statistics 
    GROUP BY player_id HAVING AVG(rating_score) > 8.0
);

-- Xóa thống kê có thẻ vàng > 2
DELETE FROM player_statistics WHERE yellow_cards > 2;


-- PHẦN 3: TRUY VẤN CƠ BẢN
-- -----------------------------------------------------------------------------

-- Câu 1: Lương > 50tr hoặc Midfielder
SELECT full_name, jersey_number, position 
FROM players 
WHERE salary > 50000000 OR position = 'Midfielder';

-- Câu 2: Thứ hạng 1-5 và sân bắt đầu bằng "S"
SELECT team_name, stadium 
FROM teams 
WHERE (ranking_position BETWEEN 1 AND 5) AND stadium LIKE 'S%';

-- Câu 3: Sắp xếp ngày mới nhất, trang 2 (3 bản ghi mỗi trang)
SELECT match_id, stadium, match_date 
FROM matches 
ORDER BY match_date DESC 
LIMIT 3 OFFSET 3;


-- PHẦN 4: TRUY VẤN NÂNG CAO
-- -----------------------------------------------------------------------------

-- Câu 1: Thông tin cầu thủ kèm bàn thắng/kiến tạo
SELECT p.full_name, t.team_name, SUM(ps.goals) AS total_goals, SUM(ps.assists) AS total_assists
FROM players p
JOIN teams t ON p.team_id = t.team_id
LEFT JOIN player_statistics ps ON p.player_id = ps.player_id
GROUP BY p.player_id, p.full_name, t.team_name;

-- Câu 2: Đội có tổng bàn thắng > 10
SELECT t.team_name, SUM(ps.goals) AS team_total_goals
FROM teams t
JOIN players p ON t.team_id = p.team_id
JOIN player_statistics ps ON p.player_id = ps.player_id
GROUP BY t.team_id
HAVING team_total_goals > 10;

-- Câu 3: Cầu thủ có lương cao nhất
SELECT player_id, full_name, salary 
FROM players 
WHERE salary = (SELECT MAX(salary) FROM players);


-- PHẦN 5: INDEX & VIEW
-- -----------------------------------------------------------------------------

-- Câu 1: Index tối ưu truy vấn theo vị trí và lương
CREATE INDEX idx_position_salary ON players(position, salary);

-- Câu 2: View thống kê đội bóng
CREATE VIEW team_summary AS
SELECT t.team_name, COUNT(p.player_id) AS total_players, SUM(p.salary) AS total_budget
FROM teams t
LEFT JOIN players p ON t.team_id = p.team_id
WHERE p.salary > 0 OR p.salary IS NULL
GROUP BY t.team_id;



-- PHẦN 7: STORED PROCEDURE
-- -----------------------------------------------------------------------------

-- Câu 1: Phân loại cầu thủ dựa trên bàn thắng
DELIMITER //
CREATE PROCEDURE check_player_performance(IN p_id INT)
BEGIN
    DECLARE total_goals INT;
    SELECT SUM(goals) INTO total_goals FROM player_statistics WHERE player_id = p_id;
    
    IF total_goals > 20 THEN SELECT 'Excellent' AS result;
    ELSEIF total_goals >= 10 THEN SELECT 'Good' AS result;
    ELSE SELECT 'Average' AS result;
    END IF;
END //
DELIMITER ;

-- Câu 2: Procedure chuyển nhượng với Transaction
-- Tạo bảng log transfer_history trước
CREATE TABLE transfer_history (
    log_id INT AUTO_INCREMENT PRIMARY KEY,
    player_id INT,
    old_team_id INT,
    new_team_id INT,
    transfer_date DATETIME DEFAULT CURRENT_TIMESTAMP
);

DELIMITER //
CREATE PROCEDURE transfer_player(IN p_id INT, IN new_t_id INT)
BEGIN
    DECLARE old_t_id INT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
    END;

    START TRANSACTION;
        -- Lấy team cũ
        SELECT team_id INTO old_t_id FROM players WHERE player_id = p_id;
        
        -- Cập nhật team mới
        UPDATE players SET team_id = new_t_id WHERE player_id = p_id;
        
        -- Ghi log
        INSERT INTO transfer_history(player_id, old_team_id, new_team_id) 
        VALUES (p_id, old_t_id, new_t_id);
    COMMIT;
END //
DELIMITER ;