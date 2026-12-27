create database HelpDeskDB;

use HelpDeskDB;

create table role(
	role_id int primary key identity(1,1),
	role_name varchar(50) unique,
	description varchar(255),
	created_at timestamp
);


create table department(
	department_id int primary key identity(1,1),
	department_name VARCHAR(100) unique, 
	location VARCHAR(100), 
	created_at TIMESTAMP
);

create table userr(
	user_id int primary key identity(1,1), 
	role_id INT, 
	department_id INT, 
	first VARCHAR(50),
	last VARCHAR(50),
	email VARCHAR(100) unique, 
	password_hash VARCHAR(255), 
	phone VARCHAR(20), 
	is_active bit default 0, 
	created_at TIMESTAMP,
	CONSTRAINT FK_department FOREIGN KEY (department_id) REFERENCES department(department_id),
	CONSTRAINT FK_role FOREIGN KEY (role_id) REFERENCES role(role_id)
);


create table team(
	team_id int primary key identity(1,1), 
	department_id INT, 
	team_name VARCHAR(100) unique, 
	description VARCHAR(255), 
	created_at TIMESTAMP,
	CONSTRAINT FK_team_department FOREIGN KEY (department_id) REFERENCES department(department_id),
);


create table team_member(
	team_member_id INT primary key identity(1,1),
	team_id INT unique,
	user_id INT unique,
	team_role VARCHAR(50),
	joined_at DATE, 
	is_active bit default 0,
	CONSTRAINT FK_team_member FOREIGN KEY (team_id) REFERENCES team(team_id),
	CONSTRAINT FK_team_member_user FOREIGN KEY (user_id) REFERENCES userr(user_id)
);

create table asset(
	asset_id INT primary key identity(1,1),
	asset_tag VARCHAR(50) unique,
	asset_type VARCHAR(50), 
	serial_number VARCHAR(100), 
	model VARCHAR(100), 
	status VARCHAR(30), 
	user_id INT NULL, 
	purchased_at DATE,
	CONSTRAINT FK_asset FOREIGN KEY (user_id) REFERENCES userr(user_id),

);


create table ticket(
	ticket_id INT primary key identity(1,1),
	ticket_number VARCHAR(30) unique, 
	user_id INT, 
	team_id INT, 
	asset_id INT NULL, 
	title VARCHAR(30),
	description VARCHAR(30), 
	category VARCHAR,
	priority VARCHAR,
	status VARCHAR, 
	created_at date,
	updated_at date,
	closed_at TIMESTAMP,
	CONSTRAINT FK_ticket_user FOREIGN KEY (user_id) REFERENCES userr(user_id),
	CONSTRAINT FK_ticket_team FOREIGN KEY (team_id) REFERENCES team(team_id),
	CONSTRAINT FK_ticket_asset FOREIGN KEY (asset_id) REFERENCES asset(asset_id)
);


create table ticket_sla(
	sla_id INT primary key identity(1,1),
	ticket_id INT unique not null,
	target_response_min INT,
	target_resolution_min INT,
	first_response_at date,
	resolved_at TIMESTAMP NULL,
	breached bit default 0,
	CONSTRAINT FK_ticket_sla FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
);


create table ticket_assignment(
	assignment_id INT primary key identity(1,1),
	ticket_id INT unique,
	technician_id INT unique,
	assigned_by INT unique,
	assigned_at TIMESTAMP, 
	responsibility VARCHAR(50),
	status VARCHAR(50),
	CONSTRAINT FK_ticket_assignment FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id),
	CONSTRAINT FK_ticket_technician_id FOREIGN KEY (technician_id) REFERENCES userr(user_id),
	CONSTRAINT FK_ticket_assigned_by FOREIGN KEY (assigned_by) REFERENCES userr(user_id)
);


create table TICKET_COMMENT(
	comment_id INT primary key identity(1,1),
	ticket_id INT,
	user_id INT,
	content TEXT,
	is_internal bit default 0,
	created_at date,
	updated_at TIMESTAMP,
	CONSTRAINT FK_ticket_comment FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id),
	CONSTRAINT FK_ticket_user_id FOREIGN KEY (user_id) REFERENCES userr(user_id),
);