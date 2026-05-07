create database SocialNetwork ;
use SocialNetwork ;

CREATE TABLE users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


CREATE TABLE posts (
    post_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    is_deleted BOOLEAN DEFAULT FALSE,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);

CREATE TABLE comments (
    comment_id INT AUTO_INCREMENT PRIMARY KEY,
    post_id INT NOT NULL,
    user_id INT NOT NULL,
    content TEXT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) ,
    FOREIGN KEY (user_id) REFERENCES users(user_id) 
);


CREATE TABLE friends (
    user_id INT NOT NULL,
    friend_id INT NOT NULL,
    status ENUM('pending','accepted','rejected') DEFAULT 'pending',
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, friend_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (friend_id) REFERENCES users(user_id) ,
    CHECK (user_id != friend_id)
);


CREATE TABLE likes (
    user_id INT NOT NULL,
    post_id INT NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY(user_id, post_id),
    FOREIGN KEY (user_id) REFERENCES users(user_id) ,
    FOREIGN KEY (post_id) REFERENCES posts(post_id) 
);


INSERT INTO users(username, password, email)
VALUES 
('DuongSo', 'pass123', 'Gnoudmal@example.com'),
('AnhTC', 'pass123', 'anhtc@example.com'),
('carol', 'pass123', 'carol@example.com');

INSERT INTO posts(user_id, content)
VALUES
(1, 'Nộp bài đi các em!'),
(2, 'Nhớ meeting nhé!'),
(3, 'Hôm nay chúng ta học bài 12!');

INSERT INTO likes(user_id, post_id)
VALUES
(2, 1),
(3, 1),
(1, 2);

INSERT INTO comments(post_id, user_id, content)
VALUES
(1, 2, 'Thầy Dương chất quá!'),
(2, 3, 'Thầy ơi còn cứu được không ạ!'),
(3, 1, 'Thầy ơi, meeting nhưng quên gửi link ạ :(((.');

INSERT INTO friends(user_id, friend_id, status)
VALUES
(1, 2, 'accepted'),
(1, 3, 'pending'),
(2, 3, 'accepted');

create index idx_post_created_at on Posts(created_at);

create view vw_UserInfor as
	select user_id, username, email, created_at
    from Users;

create view vw_PostStatistics as
	select p.post_id, p.content, u.username, count(l.user_id) as total_likes, count(c.post_id) as total_comments
    from Posts p
    join Users u on u.user_id = p.user_id
    left join Likes l on l.post_id = p.post_id
    left join Comments c on c.post_id = p.post_id
    group by p.post_id, p.content, u.username;

select *
from vw_PostStatistics;

DELIMITER //
create procedure sp_AddUser(in p_username varchar(50), in p_password varchar(255), in p_email varchar(100), out message varchar(100)) 
begin
	if exists (
		select user_id
        from Users
        where email = p_email
    )
    then set message = 'Email đã được sử dụng';
    else 
		insert into Users(username, password, email)
        values
			(p_username, p_password, p_email);
	end if;
end
// DELIMITER ;

call sp_AddUser('minh_nguyen', '12345678', 'deptraiso1ptit@gmail.com', @message);
select @message;

DELIMITER //
create procedure sp_CreatePost(p_user_id int, p_content text, out p_post_id int)
begin
	insert into Posts (user_id, content)
    values
		(p_user_id, p_content);

	set p_post_id = last_insert_id();
end
// DELIMITER ;

call sp_CreatePost(1, 'abcde', @post_id);
select @post_id;

DELIMITER //
create procedure sp_GetFriends(p_user_id int, p_limit int, p_offset int)
begin
	select u.username, u.email
    from Users u
    join Friends f on f.friend_id = u.user_id
    where f.user_id = p_user_id and status = 'accepted'
    limit p_limit offset p_offset;
end
// DELIMITER ;

call sp_GetFriends(1, 3, 0);