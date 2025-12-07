-- Migration: add initial entities for company, positions, interview flows, etc.
BEGIN;

-- Companies
CREATE TABLE IF NOT EXISTS company (
  id SERIAL PRIMARY KEY,
  name VARCHAR(200) NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE
);
CREATE INDEX IF NOT EXISTS idx_company_name ON company(name);

-- Interview flows and types
CREATE TABLE IF NOT EXISTS interview_flow (
  id SERIAL PRIMARY KEY,
  description TEXT
);

CREATE TABLE IF NOT EXISTS interview_type (
  id SERIAL PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  description TEXT
);
CREATE INDEX IF NOT EXISTS idx_interview_type_name ON interview_type(name);

-- Steps inside a flow
CREATE TABLE IF NOT EXISTS interview_step (
  id SERIAL PRIMARY KEY,
  interview_flow_id INT NOT NULL,
  interview_type_id INT NOT NULL,
  name VARCHAR(200) NOT NULL,
  order_index INT NOT NULL,
  CONSTRAINT fk_interview_flow FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE CASCADE,
  CONSTRAINT fk_interview_type FOREIGN KEY (interview_type_id) REFERENCES interview_type(id) ON DELETE RESTRICT
);
CREATE INDEX IF NOT EXISTS idx_interview_step_flow ON interview_step(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_type ON interview_step(interview_type_id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_interview_flow_order ON interview_step(interview_flow_id, order_index);

-- Employees
CREATE TABLE IF NOT EXISTS employee (
  id SERIAL PRIMARY KEY,
  company_id INT NOT NULL,
  name VARCHAR(200) NOT NULL,
  email VARCHAR(255) NOT NULL,
  role VARCHAR(100) NOT NULL,
  is_active BOOLEAN DEFAULT true NOT NULL,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  CONSTRAINT fk_employee_company FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_employee_company ON employee(company_id);
CREATE INDEX IF NOT EXISTS idx_employee_email ON employee(email);

-- Positions
CREATE TABLE IF NOT EXISTS position (
  id SERIAL PRIMARY KEY,
  company_id INT NOT NULL,
  interview_flow_id INT NOT NULL,
  title VARCHAR(200) NOT NULL,
  description TEXT,
  status VARCHAR(50) NOT NULL DEFAULT 'OPEN',
  is_visible BOOLEAN DEFAULT true NOT NULL,
  location VARCHAR(200),
  job_description TEXT,
  requirements TEXT,
  responsibilities TEXT,
  salary_min NUMERIC(12,2),
  salary_max NUMERIC(12,2),
  employment_type VARCHAR(50),
  benefits TEXT,
  company_description TEXT,
  application_deadline TIMESTAMP WITH TIME ZONE,
  contact_info VARCHAR(255),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  updated_at TIMESTAMP WITH TIME ZONE,
  CONSTRAINT fk_position_company FOREIGN KEY (company_id) REFERENCES company(id) ON DELETE CASCADE,
  CONSTRAINT fk_position_flow FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id) ON DELETE RESTRICT
);
CREATE INDEX IF NOT EXISTS idx_position_company ON position(company_id);
CREATE INDEX IF NOT EXISTS idx_position_status ON position(status);
CREATE INDEX IF NOT EXISTS idx_position_title ON position(title);

-- Applications
-- Note: assumes `candidate` table already exists (from previous schema)
CREATE TABLE IF NOT EXISTS application (
  id SERIAL PRIMARY KEY,
  position_id INT NOT NULL,
  candidate_id INT NOT NULL,
  application_date TIMESTAMP WITH TIME ZONE DEFAULT now() NOT NULL,
  status VARCHAR(50) NOT NULL DEFAULT 'APPLIED',
  notes TEXT,
  CONSTRAINT fk_application_position FOREIGN KEY (position_id) REFERENCES position(id) ON DELETE CASCADE,
  CONSTRAINT fk_application_candidate FOREIGN KEY (candidate_id) REFERENCES candidate(id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_application_position ON application(position_id);
CREATE INDEX IF NOT EXISTS idx_application_candidate ON application(candidate_id);
CREATE UNIQUE INDEX IF NOT EXISTS uq_application_position_candidate ON application(position_id, candidate_id);

-- Interviews
CREATE TABLE IF NOT EXISTS interview (
  id SERIAL PRIMARY KEY,
  application_id INT NOT NULL,
  interview_step_id INT NOT NULL,
  employee_id INT NOT NULL,
  interview_date TIMESTAMP WITH TIME ZONE,
  result VARCHAR(50) DEFAULT 'PENDING',
  score INT,
  notes TEXT,
  CONSTRAINT fk_interview_application FOREIGN KEY (application_id) REFERENCES application(id) ON DELETE CASCADE,
  CONSTRAINT fk_interview_step FOREIGN KEY (interview_step_id) REFERENCES interview_step(id) ON DELETE RESTRICT,
  CONSTRAINT fk_interview_employee FOREIGN KEY (employee_id) REFERENCES employee(id) ON DELETE RESTRICT
);
CREATE INDEX IF NOT EXISTS idx_interview_application ON interview(application_id);
CREATE INDEX IF NOT EXISTS idx_interview_step ON interview(interview_step_id);
CREATE INDEX IF NOT EXISTS idx_interview_employee ON interview(employee_id);

COMMIT;
