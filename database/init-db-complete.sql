-- Smart Skill Matrix - Complete Database Initialization Script
-- This script creates the complete database schema and seeds it with sample data
-- Includes all migrations and current schema

-- Enable UUID extension
CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- ==============================================
-- CORE TABLES
-- ==============================================

-- Users table
CREATE TABLE IF NOT EXISTS users (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  email TEXT UNIQUE NOT NULL,
  password_hash TEXT NOT NULL,
  first_name TEXT NOT NULL,
  last_name TEXT NOT NULL,
  role TEXT CHECK (role IN ('admin','manager','employee')) NOT NULL,
  job_title TEXT,
  status TEXT DEFAULT 'active',
  profile_picture_url TEXT,
  refresh_token TEXT,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Departments table
CREATE TABLE IF NOT EXISTS departments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT,
  status TEXT DEFAULT 'active',
  manager_user_id UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Teams table
CREATE TABLE IF NOT EXISTS teams (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT UNIQUE NOT NULL,
  description TEXT,
  department_id UUID REFERENCES departments(id) ON DELETE SET NULL,
  manager_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Team members junction table
CREATE TABLE IF NOT EXISTS team_members (
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  role_in_team TEXT,
  joined_at TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (team_id, user_id)
);

-- Team management history table
CREATE TABLE IF NOT EXISTS team_management_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  manager_id UUID REFERENCES users(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ DEFAULT now(),
  unassigned_at TIMESTAMPTZ,
  reason TEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Skills table
CREATE TABLE IF NOT EXISTS skills (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  type TEXT CHECK (type IN ('hard','soft')) NOT NULL,
  category TEXT,
  description TEXT,
  max_level INT DEFAULT 5,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Unique constraint for skill name and type
CREATE UNIQUE INDEX IF NOT EXISTS uniq_skill_name_type ON skills(name, type);

-- User skills junction table
CREATE TABLE IF NOT EXISTS user_skills (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  skill_id UUID REFERENCES skills(id) ON DELETE CASCADE,
  level INT CHECK (level BETWEEN 1 AND 5) NOT NULL,
  last_updated_at TIMESTAMPTZ DEFAULT now(),
  UNIQUE (user_id, skill_id)
);

-- User skill history table
CREATE TABLE IF NOT EXISTS user_skill_history (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  skill_id UUID REFERENCES skills(id) ON DELETE CASCADE,
  from_level INT,
  to_level INT,
  reason TEXT,
  approved_by UUID REFERENCES users(id),
  approved_at TIMESTAMPTZ,
  attachment_file_id UUID,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Skill requests table
CREATE TABLE IF NOT EXISTS skill_requests (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  requester_user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  type TEXT CHECK (type IN ('add_existing','upgrade','create_new')) NOT NULL,
  skill_id UUID REFERENCES skills(id),
  requested_skill_name TEXT,
  current_level INT,
  target_level INT,
  granted_level INT,
  reason TEXT,
  status TEXT CHECK (status IN ('pending_manager','pending_admin','approved','rejected')) NOT NULL,
  manager_id UUID REFERENCES users(id),
  admin_id UUID REFERENCES users(id),
  manager_comment TEXT,
  admin_comment TEXT,
  certificate_file_id UUID,
  is_dismissed BOOLEAN DEFAULT FALSE,
  finalized_at TIMESTAMPTZ,
  seen_by_user BOOLEAN DEFAULT FALSE,
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Objectives table
CREATE TABLE IF NOT EXISTS objectives (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  title TEXT NOT NULL,
  description TEXT,
  category TEXT CHECK (category IN ('personal_improvement','company_project','training','certification')) NOT NULL,
  skill_id UUID REFERENCES skills(id),
  target_level INT,
  deadline DATE,
  progress INT DEFAULT 0,
  status TEXT CHECK (status IN ('not_started','in_progress','completed','overdue')) DEFAULT 'not_started',
  objective_type TEXT CHECK (objective_type IN ('individual', 'team', 'department')) DEFAULT 'individual',
  parent_objective_id UUID REFERENCES objectives(id),
  created_by UUID REFERENCES users(id),
  created_at TIMESTAMPTZ DEFAULT now(),
  updated_at TIMESTAMPTZ DEFAULT now()
);

-- Objective assignments table
CREATE TABLE IF NOT EXISTS objective_assignments (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  objective_id UUID REFERENCES objectives(id) ON DELETE CASCADE,
  assignee_type TEXT CHECK (assignee_type IN ('USER','TEAM')) NOT NULL,
  user_id UUID REFERENCES users(id),
  team_id UUID REFERENCES teams(id),
  UNIQUE (objective_id, assignee_type, user_id, team_id)
);

-- Objective updates table
CREATE TABLE IF NOT EXISTS objective_updates (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  objective_id UUID REFERENCES objectives(id) ON DELETE CASCADE,
  author_user_id UUID REFERENCES users(id),
  progress INT CHECK (progress BETWEEN 0 AND 100),
  notes TEXT,
  proof_file_id UUID,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Notifications table
CREATE TABLE IF NOT EXISTS notifications (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  type TEXT,
  title TEXT,
  body TEXT,
  entity_type TEXT,
  entity_id UUID,
  read_at TIMESTAMPTZ,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Files table
CREATE TABLE IF NOT EXISTS files (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  owner_user_id UUID REFERENCES users(id) ON DELETE SET NULL,
  original_name TEXT,
  mime_type TEXT,
  size_bytes BIGINT,
  storage_key TEXT,
  public_url TEXT,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- Activity log table
CREATE TABLE IF NOT EXISTS activity_log (
  id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  actor_user_id UUID REFERENCES users(id),
  action TEXT,
  entity_type TEXT,
  entity_id UUID,
  metadata JSONB,
  created_at TIMESTAMPTZ DEFAULT now()
);

-- ==============================================
-- MIGRATION TABLES
-- ==============================================

-- User departments junction table
CREATE TABLE IF NOT EXISTS user_departments (
  user_id UUID REFERENCES users(id) ON DELETE CASCADE,
  department_id UUID REFERENCES departments(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (user_id, department_id)
);

-- Department teams junction table
CREATE TABLE IF NOT EXISTS department_teams (
  department_id UUID REFERENCES departments(id) ON DELETE CASCADE,
  team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ DEFAULT now(),
  PRIMARY KEY (department_id, team_id)
);

-- Department managers junction table
CREATE TABLE IF NOT EXISTS department_managers (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  department_id UUID NOT NULL REFERENCES departments(id) ON DELETE CASCADE,
  user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
  assigned_at TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(department_id, user_id)
);

-- Objective contributions table
CREATE TABLE IF NOT EXISTS objective_contributions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    parent_objective_id UUID NOT NULL REFERENCES objectives(id) ON DELETE CASCADE,
    assignee_user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    task_description TEXT NOT NULL,
    status TEXT CHECK (status IN ('not_started', 'in_progress', 'completed', 'overdue')) DEFAULT 'not_started',
    progress INT DEFAULT 0 CHECK (progress BETWEEN 0 AND 100),
    notes TEXT,
    deadline DATE,
    individual_description TEXT,
    individual_file TEXT,
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(parent_objective_id, assignee_user_id, task_description)
);

-- Job titles table
CREATE TABLE IF NOT EXISTS job_titles (
    id SERIAL PRIMARY KEY,
    title VARCHAR(255) NOT NULL UNIQUE,
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Job title skill requirements table
CREATE TABLE IF NOT EXISTS job_title_skill_requirements (
    id SERIAL PRIMARY KEY,
    job_title_id INTEGER NOT NULL REFERENCES job_titles(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    required_level INTEGER NOT NULL CHECK (required_level >= 1 AND required_level <= 5),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(job_title_id, skill_id)
);

-- Job title targets table
CREATE TABLE IF NOT EXISTS job_title_targets (
    id SERIAL PRIMARY KEY,
    employee_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    job_title_id INTEGER NOT NULL REFERENCES job_titles(id) ON DELETE CASCADE,
    assigned_by UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    completed_at TIMESTAMP NULL,
    status VARCHAR(50) DEFAULT 'assigned' CHECK (status IN ('assigned', 'in_progress', 'completed')),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(employee_id, job_title_id)
);

-- Job title target progress table
CREATE TABLE IF NOT EXISTS job_title_target_progress (
    id SERIAL PRIMARY KEY,
    target_id INTEGER NOT NULL REFERENCES job_title_targets(id) ON DELETE CASCADE,
    skill_id UUID NOT NULL REFERENCES skills(id) ON DELETE CASCADE,
    required_level INTEGER NOT NULL,
    current_level INTEGER NOT NULL DEFAULT 0,
    is_completed BOOLEAN DEFAULT FALSE,
    completed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(target_id, skill_id)
);

-- User job titles table
CREATE TABLE IF NOT EXISTS user_job_titles (
    id SERIAL PRIMARY KEY,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    job_title_id INTEGER NOT NULL REFERENCES job_titles(id) ON DELETE CASCADE,
    assigned_by UUID REFERENCES users(id),
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(user_id, job_title_id)
);

-- Individual targets table
CREATE TABLE IF NOT EXISTS individual_targets (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    objective_id UUID NOT NULL REFERENCES objectives(id) ON DELETE CASCADE,
    user_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    team_id UUID REFERENCES teams(id) ON DELETE CASCADE,
    custom_title TEXT,
    custom_description TEXT,
    custom_deadline TIMESTAMPTZ,
    custom_file_path TEXT,
    progress INTEGER DEFAULT 0 CHECK (progress >= 0 AND progress <= 100),
    status VARCHAR(50) DEFAULT 'not_started' CHECK (status IN ('not_started', 'in_progress', 'completed', 'cancelled')),
    created_at TIMESTAMPTZ DEFAULT now(),
    updated_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE(objective_id, user_id)
);

-- Job title objectives table
CREATE TABLE IF NOT EXISTS job_title_objectives (
    id SERIAL PRIMARY KEY,
    job_title_id INTEGER NOT NULL REFERENCES job_titles(id) ON DELETE CASCADE,
    target_id UUID NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    assignment_type VARCHAR(50) NOT NULL CHECK (assignment_type IN ('individual', 'team')),
    notes TEXT,
    status VARCHAR(50) DEFAULT 'assigned' CHECK (status IN ('assigned', 'in_progress', 'completed')),
    progress_percentage INTEGER DEFAULT 0 CHECK (progress_percentage >= 0 AND progress_percentage <= 100),
    parent_objective_id UUID REFERENCES objectives(id),
    assigned_by UUID REFERENCES users(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ==============================================
-- INDEXES
-- ==============================================

-- Core table indexes
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);
CREATE INDEX IF NOT EXISTS idx_users_role ON users(role);
CREATE INDEX IF NOT EXISTS idx_skill_requests_status ON skill_requests(status);
CREATE INDEX IF NOT EXISTS idx_objectives_status ON objectives(status);
CREATE INDEX IF NOT EXISTS idx_notifications_user_read ON notifications(user_id, read_at);
CREATE INDEX IF NOT EXISTS idx_activity_log_actor ON activity_log(actor_user_id);
CREATE INDEX IF NOT EXISTS idx_activity_log_entity ON activity_log(entity_type, entity_id);

-- Migration table indexes
CREATE INDEX IF NOT EXISTS idx_user_departments_user_id ON user_departments(user_id);
CREATE INDEX IF NOT EXISTS idx_user_departments_department_id ON user_departments(department_id);
CREATE INDEX IF NOT EXISTS idx_department_managers_department_id ON department_managers(department_id);
CREATE INDEX IF NOT EXISTS idx_department_managers_user_id ON department_managers(user_id);
CREATE INDEX IF NOT EXISTS idx_objective_contributions_parent ON objective_contributions(parent_objective_id);
CREATE INDEX IF NOT EXISTS idx_objective_contributions_assignee ON objective_contributions(assignee_user_id);
CREATE INDEX IF NOT EXISTS idx_objective_contributions_status ON objective_contributions(status);
CREATE INDEX IF NOT EXISTS idx_job_title_skill_requirements_job_title_id ON job_title_skill_requirements(job_title_id);
CREATE INDEX IF NOT EXISTS idx_job_title_skill_requirements_skill_id ON job_title_skill_requirements(skill_id);
CREATE INDEX IF NOT EXISTS idx_job_title_targets_employee_id ON job_title_targets(employee_id);
CREATE INDEX IF NOT EXISTS idx_job_title_targets_job_title_id ON job_title_targets(job_title_id);
CREATE INDEX IF NOT EXISTS idx_job_title_targets_assigned_by ON job_title_targets(assigned_by);
CREATE INDEX IF NOT EXISTS idx_job_title_target_progress_target_id ON job_title_target_progress(target_id);
CREATE INDEX IF NOT EXISTS idx_job_title_target_progress_skill_id ON job_title_target_progress(skill_id);

-- ==============================================
-- TRIGGERS AND FUNCTIONS
-- ==============================================

-- Create updated_at trigger function
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = now();
    RETURN NEW;
END;
$$ language 'plpgsql';

-- Apply triggers to tables with updated_at
DROP TRIGGER IF EXISTS update_users_updated_at ON users;
CREATE TRIGGER update_users_updated_at BEFORE UPDATE ON users FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_departments_updated_at ON departments;
CREATE TRIGGER update_departments_updated_at BEFORE UPDATE ON departments FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_teams_updated_at ON teams;
CREATE TRIGGER update_teams_updated_at BEFORE UPDATE ON teams FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_skill_requests_updated_at ON skill_requests;
CREATE TRIGGER update_skill_requests_updated_at BEFORE UPDATE ON skill_requests FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

DROP TRIGGER IF EXISTS update_objectives_updated_at ON objectives;
CREATE TRIGGER update_objectives_updated_at BEFORE UPDATE ON objectives FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Individual targets triggers
CREATE TRIGGER update_individual_targets_updated_at BEFORE UPDATE ON individual_targets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Job title triggers
CREATE TRIGGER update_job_titles_updated_at BEFORE UPDATE ON job_titles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_job_title_skill_requirements_updated_at BEFORE UPDATE ON job_title_skill_requirements FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_job_title_targets_updated_at BEFORE UPDATE ON job_title_targets FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_job_title_target_progress_updated_at BEFORE UPDATE ON job_title_target_progress FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_user_job_titles_updated_at BEFORE UPDATE ON user_job_titles FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();
CREATE TRIGGER update_job_title_objectives_updated_at BEFORE UPDATE ON job_title_objectives FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Objective contributions trigger
CREATE TRIGGER update_objective_contributions_updated_at BEFORE UPDATE ON objective_contributions FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();

-- Parent objective progress update trigger
CREATE OR REPLACE FUNCTION update_parent_objective_progress()
RETURNS TRIGGER AS $$
BEGIN
    -- Calculate average progress of all contributions for the parent objective
    UPDATE objectives 
    SET progress = (
        SELECT COALESCE(AVG(progress), 0)
        FROM objective_contributions 
        WHERE parent_objective_id = COALESCE(NEW.parent_objective_id, OLD.parent_objective_id)
    )
    WHERE id = COALESCE(NEW.parent_objective_id, OLD.parent_objective_id);
    
    RETURN COALESCE(NEW, OLD);
END;
$$ language 'plpgsql';

CREATE TRIGGER trigger_update_parent_objective_progress
    AFTER INSERT OR UPDATE OR DELETE ON objective_contributions
    FOR EACH ROW
    EXECUTE FUNCTION update_parent_objective_progress();

-- ==============================================
-- HELPER FUNCTIONS
-- ==============================================

-- Department management functions
CREATE OR REPLACE FUNCTION add_user_to_department(user_uuid UUID, dept_uuid UUID)
RETURNS VOID AS $$
BEGIN
  INSERT INTO user_departments (user_id, department_id, assigned_at)
  VALUES (user_uuid, dept_uuid, NOW())
  ON CONFLICT (user_id, department_id) DO NOTHING;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION remove_user_from_department(user_uuid UUID, dept_uuid UUID)
RETURNS VOID AS $$
BEGIN
  DELETE FROM user_departments 
  WHERE user_id = user_uuid AND department_id = dept_uuid;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION add_manager_to_department(manager_uuid UUID, dept_uuid UUID)
RETURNS VOID AS $$
BEGIN
  INSERT INTO department_managers (department_id, user_id)
  VALUES (dept_uuid, manager_uuid)
  ON CONFLICT (department_id, user_id) DO NOTHING;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION remove_manager_from_department(manager_uuid UUID, dept_uuid UUID)
RETURNS VOID AS $$
BEGIN
  DELETE FROM department_managers 
  WHERE user_id = manager_uuid AND department_id = dept_uuid;
END;
$$ LANGUAGE plpgsql;

-- ==============================================
-- VIEWS
-- ==============================================

-- User department view
CREATE OR REPLACE VIEW user_department_view AS
SELECT 
  u.id as user_id,
  u.first_name,
  u.last_name,
  u.email,
  u.role,
  d.id as department_id,
  d.name as department_name,
  ud.assigned_at as joined_at
FROM users u
JOIN user_departments ud ON u.id = ud.user_id
JOIN departments d ON ud.department_id = d.id
WHERE u.status = 'active';

-- Department manager view
CREATE OR REPLACE VIEW department_manager_view AS
SELECT 
  d.id as department_id,
  d.name as department_name,
  u.id as manager_id,
  u.first_name,
  u.last_name,
  u.email,
  dm.assigned_at
FROM departments d
JOIN department_managers dm ON d.id = dm.department_id
JOIN users u ON dm.user_id = u.id
WHERE u.status = 'active';

-- ==============================================
-- SAMPLE DATA
-- ==============================================

-- Insert admin user
INSERT INTO users (first_name, last_name, email, password_hash, role, job_title, status) VALUES
('Admin', 'System', 'admin@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'admin', 'System Administrator', 'active')
ON CONFLICT (email) DO NOTHING;

-- Insert departments
INSERT INTO departments (name, description, status) VALUES
('Développement', 'Équipe de développement logiciel', 'active'),
('Design', 'Équipe de design et UX/UI', 'active'),
('Marketing', 'Équipe marketing et communication', 'active'),
('Ressources Humaines', 'Équipe RH et recrutement', 'active'),
('Finance', 'Équipe finance et comptabilité', 'active')
ON CONFLICT (name) DO NOTHING;

-- Insert skills
INSERT INTO skills (name, type, category, description, max_level, is_active) VALUES
-- Technical skills
('JavaScript', 'hard', 'Programming', 'Langage de programmation web', 5, true),
('React', 'hard', 'Frontend', 'Framework JavaScript pour interfaces', 5, true),
('Node.js', 'hard', 'Backend', 'Runtime JavaScript côté serveur', 5, true),
('Python', 'hard', 'Programming', 'Langage de programmation polyvalent', 5, true),
('Java', 'hard', 'Programming', 'Langage de programmation orienté objet', 5, true),
('SQL', 'hard', 'Database', 'Langage de requête pour bases de données', 5, true),
('Docker', 'hard', 'DevOps', 'Conteneurisation d''applications', 5, true),
('AWS', 'hard', 'Cloud', 'Services cloud Amazon Web Services', 5, true),
('Git', 'hard', 'Version Control', 'Système de contrôle de version', 5, true),
('TypeScript', 'hard', 'Programming', 'Superset typé de JavaScript', 5, true),
('Figma', 'hard', 'Design', 'Outil de design d''interface', 5, true),
('Adobe Photoshop', 'hard', 'Design', 'Édition d''images professionnelle', 5, true),
('Adobe Illustrator', 'hard', 'Design', 'Design vectoriel', 5, true),
('UX Design', 'hard', 'Design', 'Design d''expérience utilisateur', 5, true),
('UI Design', 'hard', 'Design', 'Design d''interface utilisateur', 5, true),
-- Soft skills
('Communication', 'soft', 'Interpersonal', 'Compétences de communication efficace', 5, true),
('Leadership', 'soft', 'Management', 'Capacité à diriger et motiver', 5, true),
('Teamwork', 'soft', 'Collaboration', 'Travail en équipe efficace', 5, true),
('Problem Solving', 'soft', 'Analytical', 'Résolution de problèmes complexes', 5, true),
('Time Management', 'soft', 'Productivity', 'Gestion efficace du temps', 5, true),
('Adaptability', 'soft', 'Flexibility', 'Adaptation au changement', 5, true),
('Creativity', 'soft', 'Innovation', 'Pensée créative et innovation', 5, true),
('Critical Thinking', 'soft', 'Analytical', 'Pensée critique et analyse', 5, true),
('Negotiation', 'soft', 'Business', 'Compétences de négociation', 5, true),
('Project Management', 'soft', 'Management', 'Gestion de projet', 5, true)
ON CONFLICT (name, type) DO NOTHING;

-- Insert managers
INSERT INTO users (first_name, last_name, email, password_hash, role, job_title, status) VALUES
('Jean', 'Dupont', 'jean.dupont@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Directeur Développement', 'active'),
('Marie', 'Martin', 'marie.martin@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Directrice Design', 'active'),
('Pierre', 'Bernard', 'pierre.bernard@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Directeur Marketing', 'active'),
('Sophie', 'Petit', 'sophie.petit@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Directrice RH', 'active'),
('Lucas', 'Robert', 'lucas.robert@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'manager', 'Directeur Finance', 'active')
ON CONFLICT (email) DO NOTHING;

-- Insert employees
INSERT INTO users (first_name, last_name, email, password_hash, role, job_title, status) VALUES
('Alex', 'Johnson', 'alex.johnson@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'employee', 'Frontend Developer', 'active'),
('Sarah', 'Williams', 'sarah.williams@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'employee', 'React Developer', 'active'),
('David', 'Brown', 'david.brown@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'employee', 'Backend Developer', 'active'),
('Lisa', 'Davis', 'lisa.davis@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'employee', 'UX Designer', 'active'),
('Mike', 'Wilson', 'mike.wilson@smartskill.com', '$2a$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'employee', 'Marketing Specialist', 'active')
ON CONFLICT (email) DO NOTHING;

-- Insert teams
INSERT INTO teams (name, description, manager_user_id) VALUES
('Frontend Team', 'Équipe développement frontend', (SELECT id FROM users WHERE email = 'jean.dupont@smartskill.com')),
('Backend Team', 'Équipe développement backend', (SELECT id FROM users WHERE email = 'jean.dupont@smartskill.com')),
('Design Team', 'Équipe design et UX/UI', (SELECT id FROM users WHERE email = 'marie.martin@smartskill.com')),
('Marketing Team', 'Équipe marketing digital', (SELECT id FROM users WHERE email = 'pierre.bernard@smartskill.com')),
('HR Team', 'Équipe ressources humaines', (SELECT id FROM users WHERE email = 'sophie.petit@smartskill.com'))
ON CONFLICT (name) DO NOTHING;

-- Assign managers to departments
UPDATE departments SET manager_user_id = (SELECT id FROM users WHERE email = 'jean.dupont@smartskill.com') WHERE name = 'Développement';
UPDATE departments SET manager_user_id = (SELECT id FROM users WHERE email = 'marie.martin@smartskill.com') WHERE name = 'Design';
UPDATE departments SET manager_user_id = (SELECT id FROM users WHERE email = 'pierre.bernard@smartskill.com') WHERE name = 'Marketing';
UPDATE departments SET manager_user_id = (SELECT id FROM users WHERE email = 'sophie.petit@smartskill.com') WHERE name = 'Ressources Humaines';
UPDATE departments SET manager_user_id = (SELECT id FROM users WHERE email = 'lucas.robert@smartskill.com') WHERE name = 'Finance';

-- Link teams to departments
UPDATE teams SET department_id = (SELECT id FROM departments WHERE name = 'Développement') WHERE name IN ('Frontend Team', 'Backend Team');
UPDATE teams SET department_id = (SELECT id FROM departments WHERE name = 'Design') WHERE name = 'Design Team';
UPDATE teams SET department_id = (SELECT id FROM departments WHERE name = 'Marketing') WHERE name = 'Marketing Team';
UPDATE teams SET department_id = (SELECT id FROM departments WHERE name = 'Ressources Humaines') WHERE name = 'HR Team';

-- Add team members
INSERT INTO team_members (team_id, user_id, role_in_team) VALUES
((SELECT id FROM teams WHERE name = 'Frontend Team'), (SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), 'member'),
((SELECT id FROM teams WHERE name = 'Frontend Team'), (SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), 'member'),
((SELECT id FROM teams WHERE name = 'Backend Team'), (SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), 'member'),
((SELECT id FROM teams WHERE name = 'Design Team'), (SELECT id FROM users WHERE email = 'lisa.davis@smartskill.com'), 'member'),
((SELECT id FROM teams WHERE name = 'Marketing Team'), (SELECT id FROM users WHERE email = 'mike.wilson@smartskill.com'), 'member')
ON CONFLICT (team_id, user_id) DO NOTHING;

-- Add users to departments
INSERT INTO user_departments (user_id, department_id) VALUES
((SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), (SELECT id FROM departments WHERE name = 'Développement')),
((SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), (SELECT id FROM departments WHERE name = 'Développement')),
((SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), (SELECT id FROM departments WHERE name = 'Développement')),
((SELECT id FROM users WHERE email = 'lisa.davis@smartskill.com'), (SELECT id FROM departments WHERE name = 'Design')),
((SELECT id FROM users WHERE email = 'mike.wilson@smartskill.com'), (SELECT id FROM departments WHERE name = 'Marketing'))
ON CONFLICT (user_id, department_id) DO NOTHING;

-- Link teams to departments
INSERT INTO department_teams (department_id, team_id) VALUES
((SELECT id FROM departments WHERE name = 'Développement'), (SELECT id FROM teams WHERE name = 'Frontend Team')),
((SELECT id FROM departments WHERE name = 'Développement'), (SELECT id FROM teams WHERE name = 'Backend Team')),
((SELECT id FROM departments WHERE name = 'Design'), (SELECT id FROM teams WHERE name = 'Design Team')),
((SELECT id FROM departments WHERE name = 'Marketing'), (SELECT id FROM teams WHERE name = 'Marketing Team')),
((SELECT id FROM departments WHERE name = 'Ressources Humaines'), (SELECT id FROM teams WHERE name = 'HR Team'))
ON CONFLICT (department_id, team_id) DO NOTHING;

-- Assign some skills to users
INSERT INTO user_skills (user_id, skill_id, level) VALUES
((SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), (SELECT id FROM skills WHERE name = 'JavaScript'), 4),
((SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), (SELECT id FROM skills WHERE name = 'React'), 5),
((SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), (SELECT id FROM skills WHERE name = 'React'), 4),
((SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), (SELECT id FROM skills WHERE name = 'TypeScript'), 3),
((SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), (SELECT id FROM skills WHERE name = 'Node.js'), 4),
((SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), (SELECT id FROM skills WHERE name = 'Python'), 3),
((SELECT id FROM users WHERE email = 'lisa.davis@smartskill.com'), (SELECT id FROM skills WHERE name = 'UX Design'), 5),
((SELECT id FROM users WHERE email = 'lisa.davis@smartskill.com'), (SELECT id FROM skills WHERE name = 'Figma'), 4),
((SELECT id FROM users WHERE email = 'mike.wilson@smartskill.com'), (SELECT id FROM skills WHERE name = 'Communication'), 4),
((SELECT id FROM users WHERE email = 'mike.wilson@smartskill.com'), (SELECT id FROM skills WHERE name = 'Project Management'), 3)
ON CONFLICT (user_id, skill_id) DO NOTHING;

-- Insert job titles
INSERT INTO job_titles (title, description) VALUES 
('Junior Software Engineer', 'Entry-level software development position'),
('Senior Software Engineer', 'Advanced software development position with leadership responsibilities'),
('Frontend Developer', 'Specialized in frontend technologies and user interface development'),
('Backend Developer', 'Specialized in backend technologies and server-side development'),
('Full Stack Developer', 'Proficient in both frontend and backend technologies'),
('DevOps Engineer', 'Specialized in deployment, automation, and infrastructure management'),
('Data Scientist', 'Specialized in data analysis, machine learning, and statistical modeling'),
('Product Manager', 'Responsible for product strategy, planning, and execution')
ON CONFLICT (title) DO NOTHING;

-- Insert job title skill requirements
INSERT INTO job_title_skill_requirements (job_title_id, skill_id, required_level) 
SELECT 
    jt.id,
    s.id,
    CASE 
        WHEN jt.title = 'Junior Software Engineer' AND s.name = 'JavaScript' THEN 2
        WHEN jt.title = 'Junior Software Engineer' AND s.name = 'Python' THEN 2
        WHEN jt.title = 'Junior Software Engineer' AND s.name = 'Git' THEN 2
        WHEN jt.title = 'Senior Software Engineer' AND s.name = 'React' THEN 4
        WHEN jt.title = 'Senior Software Engineer' AND s.name = 'Python' THEN 3
        WHEN jt.title = 'Senior Software Engineer' AND s.name = 'Node.js' THEN 3
        WHEN jt.title = 'Senior Software Engineer' AND s.name = 'Leadership' THEN 3
        WHEN jt.title = 'Frontend Developer' AND s.name = 'React' THEN 4
        WHEN jt.title = 'Frontend Developer' AND s.name = 'JavaScript' THEN 4
        WHEN jt.title = 'Backend Developer' AND s.name = 'Python' THEN 4
        WHEN jt.title = 'Backend Developer' AND s.name = 'Node.js' THEN 3
        ELSE 2
    END
FROM job_titles jt, skills s 
WHERE (jt.title = 'Junior Software Engineer' AND s.name IN ('JavaScript', 'Python', 'Git'))
   OR (jt.title = 'Senior Software Engineer' AND s.name IN ('React', 'Python', 'Node.js', 'Leadership', 'Git'))
   OR (jt.title = 'Frontend Developer' AND s.name IN ('React', 'JavaScript', 'Git'))
   OR (jt.title = 'Backend Developer' AND s.name IN ('Python', 'Node.js', 'Git'))
ON CONFLICT (job_title_id, skill_id) DO NOTHING;

-- Create some sample objectives
INSERT INTO objectives (title, description, category, skill_id, target_level, deadline, progress, status, created_by) VALUES
('Améliorer React', 'Développer les compétences en React pour atteindre le niveau 5', 'personal_improvement', (SELECT id FROM skills WHERE name = 'React'), 5, '2024-06-30', 75, 'in_progress', (SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com')),
('Apprendre TypeScript', 'Maîtriser TypeScript pour améliorer la qualité du code', 'training', (SELECT id FROM skills WHERE name = 'TypeScript'), 4, '2024-05-15', 50, 'in_progress', (SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com')),
('Certification AWS', 'Obtenir la certification AWS Solutions Architect', 'certification', (SELECT id FROM skills WHERE name = 'AWS'), 3, '2024-08-30', 25, 'not_started', (SELECT id FROM users WHERE email = 'david.brown@smartskill.com'))
ON CONFLICT DO NOTHING;

-- Assign objectives to users
INSERT INTO objective_assignments (objective_id, assignee_type, user_id, team_id) VALUES
((SELECT id FROM objectives WHERE title = 'Améliorer React'), 'USER', (SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), NULL),
((SELECT id FROM objectives WHERE title = 'Apprendre TypeScript'), 'USER', (SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), NULL),
((SELECT id FROM objectives WHERE title = 'Certification AWS'), 'USER', (SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), NULL)
ON CONFLICT (objective_id, assignee_type, user_id, team_id) DO NOTHING;

-- Create some sample skill requests
INSERT INTO skill_requests (requester_user_id, type, skill_id, requested_skill_name, current_level, target_level, reason, status) VALUES
((SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), 'upgrade', (SELECT id FROM skills WHERE name = 'JavaScript'), 'JavaScript', 4, 5, 'Besoin d''améliorer mes compétences JavaScript pour le projet actuel', 'pending_manager'),
((SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), 'add_existing', (SELECT id FROM skills WHERE name = 'Docker'), 'Docker', 0, 3, 'Apprentissage de Docker pour améliorer le déploiement', 'pending_manager'),
((SELECT id FROM users WHERE email = 'david.brown@smartskill.com'), 'create_new', NULL, 'Kubernetes', 0, 2, 'Nouvelle compétence requise pour l''orchestration de conteneurs', 'pending_admin')
ON CONFLICT DO NOTHING;

-- Create some sample notifications
INSERT INTO notifications (user_id, type, title, body, entity_type, entity_id) VALUES
((SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com'), 'skill_request', 'Nouvelle demande de compétence', 'Votre demande d''amélioration JavaScript a été soumise', 'skill_request', (SELECT id FROM skill_requests WHERE requester_user_id = (SELECT id FROM users WHERE email = 'alex.johnson@smartskill.com') LIMIT 1)),
((SELECT id FROM users WHERE email = 'sarah.williams@smartskill.com'), 'objective_update', 'Objectif mis à jour', 'Votre objectif TypeScript a été mis à jour', 'objective', (SELECT id FROM objectives WHERE title = 'Apprendre TypeScript'))
ON CONFLICT DO NOTHING;

COMMIT;
