create database SupportTicketDB;

use SupportTicketDB;



create table role(
	role_id int primary key identity(1,1),
	role_name VARCHAR(50) not null unique,
	description VARCHAR(255) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT CK_role_name CHECK (role_name IN ('Customer', 'Agent', 'Administrator'))
);


create table [user](
	user_id int primary key identity(1,1),
	role_id INT not null,
	first_name VARCHAR(50) not null,
	last_name VARCHAR(50) not null,
	email VARCHAR(100) not null unique,
	password_hash VARCHAR(255) not null,
	phone VARCHAR(20) null,
	is_active bit not null default 1,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT FK_user_role FOREIGN KEY (role_id) REFERENCES role(role_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table customer_profile(
	profile_id int primary key identity(1,1),
	user_id INT not null unique,
	company_name VARCHAR(150) null,
	country VARCHAR(80) null,
	preferred_language VARCHAR(30) not null default 'English',
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT FK_customer_profile_user FOREIGN KEY (user_id) REFERENCES [user](user_id)
		ON DELETE CASCADE ON UPDATE NO ACTION
);


create table ticket_category(
	category_id int primary key identity(1,1),
	category_name VARCHAR(100) not null unique,
	description VARCHAR(255) null,
	parent_category_id INT null,
	is_active bit not null default 1
);


alter table ticket_category
	add CONSTRAINT FK_ticket_category_parent FOREIGN KEY (parent_category_id) REFERENCES ticket_category(category_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION;


create table ticket(
	ticket_id int primary key identity(1,1),
	ticket_number VARCHAR(30) not null unique,
	requester_id INT not null,
	category_id INT not null,
	subject VARCHAR(150) not null,
	description VARCHAR(MAX) not null,
	channel VARCHAR(20) not null default 'Web',
	priority VARCHAR(20) not null default 'Medium',
	status VARCHAR(20) not null default 'Open',
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	updated_at DATETIME2 not null default CURRENT_TIMESTAMP,
	closed_at DATETIME2 null,
	CONSTRAINT CK_ticket_channel CHECK (channel IN ('Web', 'Email', 'Phone', 'Chat')),
	CONSTRAINT CK_ticket_priority CHECK (priority IN ('Low', 'Medium', 'High', 'Urgent')),
	CONSTRAINT CK_ticket_status CHECK (status IN ('Open', 'In Progress', 'Pending', 'Resolved', 'Closed')),
	CONSTRAINT CK_ticket_closed_at CHECK ((status = 'Closed' AND closed_at IS NOT NULL) OR (status <> 'Closed' AND closed_at IS NULL)),
	CONSTRAINT FK_ticket_requester FOREIGN KEY (requester_id) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_category FOREIGN KEY (category_id) REFERENCES ticket_category(category_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table ticket_assignment(
	assignment_id int primary key identity(1,1),
	ticket_id INT not null,
	agent_id INT not null,
	assigned_by INT not null,
	assigned_at DATETIME2 not null default CURRENT_TIMESTAMP,
	responsibility VARCHAR(50) null,
	is_active bit not null default 1,
	CONSTRAINT UQ_ticket_assignment UNIQUE (ticket_id, agent_id),
	CONSTRAINT FK_ticket_assignment_ticket FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_assignment_agent FOREIGN KEY (agent_id) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_assignment_assigned_by FOREIGN KEY (assigned_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table tag(
	tag_id int primary key identity(1,1),
	tag_name VARCHAR(50) not null unique,
	description VARCHAR(255) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP
);


create table ticket_tag(
	ticket_tag_id int primary key identity(1,1),
	ticket_id INT not null,
	tag_id INT not null,
	tagged_by INT not null,
	tagged_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT UQ_ticket_tag UNIQUE (ticket_id, tag_id),
	CONSTRAINT FK_ticket_tag_ticket FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_tag_tag FOREIGN KEY (tag_id) REFERENCES tag(tag_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_tag_tagged_by FOREIGN KEY (tagged_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table ticket_message(
	message_id int primary key identity(1,1),
	ticket_id INT not null,
	author_id INT not null,
	message_body VARCHAR(MAX) not null,
	is_internal bit not null default 0,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	updated_at DATETIME2 null,
	CONSTRAINT FK_ticket_message_ticket FOREIGN KEY (ticket_id) REFERENCES ticket(ticket_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_message_author FOREIGN KEY (author_id) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table ticket_attachment(
	attachment_id int primary key identity(1,1),
	message_id INT not null,
	uploaded_by INT not null,
	file_name VARCHAR(255) not null,
	file_path VARCHAR(500) not null,
	file_type VARCHAR(50) not null,
	file_size_bytes BIGINT not null,
	uploaded_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT CK_ticket_attachment_size CHECK (file_size_bytes >= 0),
	CONSTRAINT FK_ticket_attachment_message FOREIGN KEY (message_id) REFERENCES ticket_message(message_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_ticket_attachment_uploaded_by FOREIGN KEY (uploaded_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);



create index IX_user_role on [user](role_id);
create index IX_ticket_category_parent on ticket_category(parent_category_id);
create index IX_ticket_requester on ticket(requester_id);
create index IX_ticket_category on ticket(category_id);
create index IX_ticket_assignment_agent on ticket_assignment(agent_id);
create index IX_ticket_assignment_assigned_by on ticket_assignment(assigned_by);
create index IX_ticket_tag_tag on ticket_tag(tag_id);
create index IX_ticket_tag_tagged_by on ticket_tag(tagged_by);
create index IX_ticket_message_ticket on ticket_message(ticket_id);
create index IX_ticket_message_author on ticket_message(author_id);
create index IX_ticket_attachment_message on ticket_attachment(message_id);
create index IX_ticket_attachment_uploaded_by on ticket_attachment(uploaded_by);


create index IX_ticket_status on ticket(status);
create index IX_ticket_priority on ticket(priority);
create index IX_ticket_created_at on ticket(created_at);
