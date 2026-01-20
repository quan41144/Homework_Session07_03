-- Create database Homework_session07_03
create database Homework_session07_03;
-- Create table
create table post(
	post_id serial primary key,
	user_id int not null,
	content text,
	tags text[],
	created_at timestamp default current_timestamp,
	is_public boolean default true
);
create table post_like(
	user_id int not null,
	post_id int not null,
	like_at timestamp default current_timestamp,
	primary key(user_id, post_id)
);

-- Tối ưu hóa truy vấn tìm kiếm bài đăng công khai theo từ khóa
create index idx_lower_content on post(lower(content));
explain analyze
select * from post
where lower(content) = 'du lịch';

-- Tối ưu hóa truy vấn lọc bài đăng theo thẻ (tags)
create index idx_gin_tags on post using gin(tags);

explain analyze
select count(*) from post
where tags @> array['travel'];

-- Tối ưu hóa truy vấn tìm bài đăng mới trong 7 ngày gần nhất
create index idx_post_recent_public
on post(created_at desc)
where is_public = true;

explain analyze
select * from post
where is_public = true and created_at >= now() - interval '7 days';

-- Phân tích chỉ mục tổng hợp (Composite Index):
-- Tạo chỉ mục (user_id, created_at DESC)
-- Kiểm tra hiệu suất khi người dùng xem “bài đăng gần đây của bạn bè”
create index idx_user_recent_posts
on post(user_id, created_at desc);
explain analyze
select * from post
where user_id in (10, 20, 30, 40, 50)
order by created_at desc
limit 10;