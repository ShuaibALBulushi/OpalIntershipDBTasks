create database DocumentManagementDB;


use DocumentManagementDB;



create table role(
	role_id int primary key identity(1,1),
	role_name VARCHAR(50) not null unique,
	description VARCHAR(255) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT CK_role_name CHECK (role_name IN ('Administrator', 'Manager', 'Employee'))
);


create table department(
	department_id int primary key identity(1,1),
	department_name VARCHAR(100) not null unique,
	location VARCHAR(100) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP
);


create table [user](
	user_id int primary key identity(1,1),
	role_id INT not null,
	department_id INT not null,
	first_name VARCHAR(50) not null,
	last_name VARCHAR(50) not null,
	email VARCHAR(100) not null unique,
	password_hash VARCHAR(255) not null,
	is_active bit not null default 1,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT FK_user_role FOREIGN KEY (role_id) REFERENCES role(role_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION,
	CONSTRAINT FK_user_department FOREIGN KEY (department_id) REFERENCES department(department_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table user_group(
	group_id int primary key identity(1,1),
	group_name VARCHAR(100) not null unique,
	department_id INT not null,
	description VARCHAR(255) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT FK_user_group_department FOREIGN KEY (department_id) REFERENCES department(department_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);



create table group_member(
	group_member_id int primary key identity(1,1),
	group_id INT not null,
	user_id INT not null,
	group_role VARCHAR(50) not null default 'Member',
	joined_at DATE not null default CURRENT_TIMESTAMP,
	is_active bit not null default 1,
	CONSTRAINT UQ_group_member UNIQUE (group_id, user_id),
	CONSTRAINT CK_group_member_role CHECK (group_role IN ('Owner', 'Member')),
	CONSTRAINT FK_group_member_group FOREIGN KEY (group_id) REFERENCES user_group(group_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_group_member_user FOREIGN KEY (user_id) REFERENCES [user](user_id)
		ON DELETE CASCADE ON UPDATE NO ACTION
);


create table folder(
	folder_id int primary key identity(1,1),
	department_id INT not null,
	parent_folder_id INT null,
	created_by INT not null,
	folder_name VARCHAR(150) not null,
	folder_path VARCHAR(500) not null,
	is_public bit not null default 0,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	updated_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT UQ_folder_parent_name UNIQUE (parent_folder_id, folder_name),
	CONSTRAINT CK_folder_not_own_parent CHECK (parent_folder_id <> folder_id),
	CONSTRAINT FK_folder_department FOREIGN KEY (department_id) REFERENCES department(department_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION,
	CONSTRAINT FK_folder_created_by FOREIGN KEY (created_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


alter table folder
	add CONSTRAINT FK_folder_parent FOREIGN KEY (parent_folder_id) REFERENCES folder(folder_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION;



create table document(
	document_id int primary key identity(1,1),
	folder_id INT not null,
	created_by INT not null,
	title VARCHAR(200) not null,
	description VARCHAR(MAX) null,
	status VARCHAR(30) not null default 'Draft',
	current_version_no INT not null default 0,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	updated_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT CK_document_status CHECK (status IN ('Draft', 'In Review', 'Published', 'Archived')),
	CONSTRAINT CK_document_current_version CHECK (current_version_no >= 0),
	CONSTRAINT FK_document_folder FOREIGN KEY (folder_id) REFERENCES folder(folder_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION,
	CONSTRAINT FK_document_created_by FOREIGN KEY (created_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);


create table document_version(
	version_id int primary key identity(1,1),
	document_id INT not null,
	uploaded_by INT not null,
	version_number INT not null,
	file_name VARCHAR(255) not null,
	file_path VARCHAR(500) not null,
	file_type VARCHAR(50) not null,
	file_size_bytes BIGINT not null,
	checksum VARCHAR(64) not null,
	change_note VARCHAR(MAX) null,
	created_at DATETIME2 not null default CURRENT_TIMESTAMP,
	CONSTRAINT UQ_document_version UNIQUE (document_id, version_number),
	CONSTRAINT CK_document_version_number CHECK (version_number >= 1),
	CONSTRAINT CK_document_version_size CHECK (file_size_bytes >= 0),
	CONSTRAINT FK_document_version_document FOREIGN KEY (document_id) REFERENCES document(document_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_document_version_uploaded_by FOREIGN KEY (uploaded_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);



create table document_share(
	share_id int primary key identity(1,1),
	document_id INT not null,
	user_id INT not null,
	permission_level VARCHAR(20) not null default 'View',
	shared_by INT not null,
	shared_at DATETIME2 not null default CURRENT_TIMESTAMP,
	expires_at DATETIME2 null,
	is_active bit not null default 1,
	CONSTRAINT UQ_document_share UNIQUE (document_id, user_id),
	CONSTRAINT CK_document_share_permission CHECK (permission_level IN ('View', 'Comment', 'Edit')),
	CONSTRAINT CK_document_share_expires CHECK (expires_at > shared_at),
	CONSTRAINT FK_document_share_document FOREIGN KEY (document_id) REFERENCES document(document_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_document_share_user FOREIGN KEY (user_id) REFERENCES [user](user_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_document_share_shared_by FOREIGN KEY (shared_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);



create table document_lock(
	lock_id int primary key identity(1,1),
	document_id INT not null unique,
	locked_by INT not null,
	locked_at DATETIME2 not null default CURRENT_TIMESTAMP,
	expires_at DATETIME2 null,
	reason VARCHAR(255) null,
	CONSTRAINT CK_document_lock_expires CHECK (expires_at > locked_at),
	CONSTRAINT FK_document_lock_document FOREIGN KEY (document_id) REFERENCES document(document_id)
		ON DELETE CASCADE ON UPDATE NO ACTION,
	CONSTRAINT FK_document_lock_locked_by FOREIGN KEY (locked_by) REFERENCES [user](user_id)
		ON DELETE NO ACTION ON UPDATE NO ACTION
);



create index IX_user_role on [user](role_id);
create index IX_user_department on [user](department_id);
create index IX_user_group_department on user_group(department_id);
create index IX_group_member_user on group_member(user_id);
create index IX_folder_department on folder(department_id);
create index IX_folder_created_by on folder(created_by);
create index IX_document_folder on document(folder_id);
create index IX_document_created_by on document(created_by);
create index IX_document_version_uploaded_by on document_version(uploaded_by);
create index IX_document_share_user on document_share(user_id);
create index IX_document_share_shared_by on document_share(shared_by);
create index IX_document_lock_locked_by on document_lock(locked_by);


create index IX_document_status on document(status);
create index IX_document_created_at on document(created_at);
create index IX_document_share_expires_at on document_share(expires_at);
create index IX_document_lock_expires_at on document_lock(expires_at);



create trigger TR_document_version_sync on document_version
after insert, delete
as
begin
	set nocount on;

	update d
	set current_version_no = isnull(
			(select max(v.version_number)
			 from document_version v
			 where v.document_id = d.document_id), 0),
		updated_at = CURRENT_TIMESTAMP
	from document d
	where d.document_id in (
		select document_id from inserted
		union
		select document_id from deleted
	);
end;



create trigger TR_document_version_immutable on document_version
after update
as
begin
	set nocount on;

	if exists (select 1 from inserted)
		throw 50001, 'Document versions are immutable. Insert a new version instead.', 1;
end;
