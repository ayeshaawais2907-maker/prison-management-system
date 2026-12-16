-- seed_test_data.sql: fictional sample records for testing the whole system.
-- Run AFTER schema_fixed.sql. Safe to run again: it empties the tables first and restarts the ids at 1.
-- All names, numbers and cases are made up. Dates are relative to today so the dashboard and reports show results.
-- Contents: 30 prisoners (22 in custody, 10 women), 3 prisons, 20 cells (6 full), 16 staff, 6 departments, 5 courts, 14 crimes,
-- 31 cases, 76 hearings (9 in the next 7 days), 15 sentences (7 ending within 30 days), 20 visitors, 50 visits,
-- 6 medical staff, 41 medical records, 9 programs and 25 enrolments. Existing records 1 to 8 are unchanged from the first version.

TRUNCATE prisoner_program, rehabilitation_program, medical_record, medical_staff,
         visit, visitor, sentence, court_hearing, case_crime, criminal_case, crime, court,
         cell_assignment, prisoner_admission, staff_assignment, staff, department,
         cell, prison, prisoner
RESTART IDENTITY CASCADE;

INSERT INTO prison (prison_name, loc, prison_type, capacity, contact_no, established_date) VALUES
 ('Riverside Central Prison', 'Lahore',  'Central',  1200, '042-1110001', '1985-03-12'),
 ('Northgate District Jail',  'Sialkot', 'District',  400, '052-1110002', '1998-07-01');

INSERT INTO department (dept_name, description) VALUES
 ('Security',       'Guards, patrols and cell checks'),
 ('Administration', 'Records, admissions and releases'),
 ('Rehabilitation', 'Education, training and counselling'),
 ('Visitation',     'Visitor screening and supervision');

INSERT INTO staff (prison_id, first_name, last_name, designation, cnic, gender, contact_no, joining_date, salary) VALUES
 (1, 'Tahir',  'Mahmood', 'Warden',        '34101-1111111-1', 'MALE',   '0311-1000001', '2015-04-01', 185000),
 (1, 'Saima',  'Anwar',   'Deputy Warden', '34101-2222222-2', 'FEMALE', '0311-1000002', '2018-09-15', 150000),
 (1, 'Adnan',  'Farooq',  'Guard',         '34101-3333333-3', 'MALE',   '0311-1000003', '2020-02-10',  65000),
 (1, 'Rubina', 'Kausar',  'Clerk',         '34101-4444444-4', 'FEMALE', '0311-1000004', '2019-06-01',  72000),
 (2, 'Shahid', 'Latif',   'Warden',        '34101-5555555-5', 'MALE',   '0311-1000005', '2016-01-20', 170000),
 (2, 'Amna',   'Rauf',    'Counsellor',    '34101-6666666-6', 'FEMALE', '0311-1000006', '2021-08-05',  95000);

INSERT INTO staff_assignment (staff_id, department_id, start_date, end_date, assign_status) VALUES
 (1, 2, '2015-04-01', NULL,         'Active'),
 (2, 1, '2018-09-15', '2022-01-01', 'Ended'),
 (2, 2, '2022-01-02', NULL,         'Active'),
 (3, 1, '2020-02-10', NULL,         'Active'),
 (4, 2, '2019-06-01', NULL,         'Active'),
 (5, 1, '2016-01-20', NULL,         'Active'),
 (6, 3, '2021-08-05', NULL,         'Active');

INSERT INTO court (court_name, loc, contact_no) VALUES
 ('Sessions Court Lahore', 'Lahore',  '042-9200001'),
 ('District Court Sialkot', 'Sialkot', '052-9200002'),
 ('High Court Bench',       'Lahore',  '042-9200003');

INSERT INTO crime (crime_name, crime_category, description, legal_reference) VALUES
 ('Theft',            'Property',  'Taking property without consent',     'Sec. 379'),
 ('Robbery',          'Property',  'Theft with force or threat',          'Sec. 392'),
 ('Fraud',            'Financial', 'Deception for financial gain',        'Sec. 420'),
 ('Assault',          'Violence',  'Physical attack on a person',         'Sec. 337'),
 ('Cyber crime',      'Digital',   'Offences using computers or networks','PECA 2016'),
 ('Drug possession',  'Narcotics', 'Holding controlled substances',       'CNSA 1997'),
 ('Forgery',          'Financial', 'Making false documents',              'Sec. 465');

INSERT INTO prisoner (first_name, last_name, father_name, cnic, gender, dob, address, city, contact, reg_date) VALUES
 ('Imran',  'Siddiqui', 'Rashid Siddiqui', '35201-1111111-1', 'MALE',   '1988-04-02', 'House 12, Gulberg',        'Lahore',  '0300-1111111', CURRENT_DATE - 650),
 ('Faisal', 'Mehmood',  'Mehmood Akhtar',  '35201-2222222-2', 'MALE',   '1992-09-18', 'Street 4, Model Town',     'Lahore',  '0301-2222222', CURRENT_DATE - 500),
 ('Zainab', 'Qureshi',  'Tariq Qureshi',   '35201-3333333-3', 'FEMALE', '1990-12-05', 'Flat 3, Johar Town',       'Lahore',  '0302-3333333', CURRENT_DATE - 330),
 ('Hassan', 'Raza',     'Raza Hussain',    '35201-4444444-4', 'MALE',   '1985-07-30', 'Mohalla Qila',             'Sialkot', NULL,           CURRENT_DATE - 700),
 ('Bilal',  'Ahmed',    'Ahmed Khan',      '35201-5555555-5', 'MALE',   '1995-01-22', 'Village Dhodha',           'Sialkot', '0303-5555555', CURRENT_DATE - 260),
 ('Kamran', 'Yousaf',   'Yousaf Ali',      '35201-6666666-6', 'MALE',   '1979-05-14', 'Block C, Samanabad',       'Lahore',  '0304-6666666', CURRENT_DATE - 900),
 ('Nadia',  'Shaikh',   'Iqbal Shaikh',    '35201-7777777-7', 'FEMALE', '1993-03-27', 'Street 9, Wapda Town',     'Lahore',  '0305-7777777', CURRENT_DATE - 210),
 ('Usman',  'Ghani',    'Ghani Ullah',     '35201-8888888-8', 'MALE',   '1987-11-11', 'Sector D, Satellite Town', 'Sialkot', '0306-8888888', CURRENT_DATE - 1200);

INSERT INTO cell (prison_id, cell_no, cell_type, max_capacity, cell_status) VALUES
 (1, 101, 'Single',    1, 'Available'),
 (1, 102, 'Shared',    4, 'Available'),
 (1, 201, 'Barrack',  12, 'Available'),
 (1, 202, 'Isolation', 1, 'Maintenance'),
 (1, 301, 'Medical',   3, 'Available'),
 (2,   1, 'Shared',    4, 'Available'),
 (2,   2, 'Single',    1, 'Available'),
 (2,   3, 'Barrack',  10, 'Available');

INSERT INTO prisoner_admission (prisoner_id, prison_id, received_by, admission_date, admission_reason, admission_status, release_date, release_type) VALUES
 (1, 1, 3, CURRENT_DATE - 650,  'Convicted',  'In Custody', NULL,                 NULL),
 (2, 1, 3, CURRENT_DATE - 500,  'Remand',     'In Custody', NULL,                 NULL),
 (3, 1, 4, CURRENT_DATE - 330,  'Convicted',  'In Custody', NULL,                 NULL),
 (4, 2, 5, CURRENT_DATE - 700,  'Convicted',  'In Custody', NULL,                 NULL),
 (5, 2, 5, CURRENT_DATE - 260,  'Remand',     'In Custody', NULL,                 NULL),
 (6, 1, 4, CURRENT_DATE - 900,  'Convicted',  'Released',   CURRENT_DATE - 300,   'Sentence completed'),
 (7, 1, 4, CURRENT_DATE - 210,  'Remand',     'In Custody', NULL,                 NULL),
 (8, 2, 5, CURRENT_DATE - 1200, 'Convicted',  'Released',   CURRENT_DATE - 800,   'Parole'),
 (8, 2, 5, CURRENT_DATE - 100,  'Re-arrest',  'In Custody', NULL,                 NULL);

INSERT INTO cell_assignment (prisoner_id, cell_id, assign_date, end_date, assign_status) VALUES
 (1, 2, CURRENT_DATE - 650,  NULL,               'Active'),
 (2, 2, CURRENT_DATE - 500,  NULL,               'Active'),
 (3, 1, CURRENT_DATE - 330,  NULL,               'Active'),
 (4, 6, CURRENT_DATE - 700,  NULL,               'Active'),
 (5, 6, CURRENT_DATE - 260,  NULL,               'Active'),
 (6, 3, CURRENT_DATE - 900,  CURRENT_DATE - 300, 'Ended'),
 (7, 5, CURRENT_DATE - 210,  NULL,               'Active'),
 (8, 8, CURRENT_DATE - 1200, CURRENT_DATE - 800, 'Ended'),
 (8, 7, CURRENT_DATE - 100,  NULL,               'Active');

INSERT INTO criminal_case (prisoner_id, court_id, case_no, filing_date, case_status, case_description) VALUES
 (1, 1, 'CR-2024-0101', CURRENT_DATE - 700, 'Closed',   'Armed robbery at a retail shop.'),
 (2, 1, 'CR-2024-0245', CURRENT_DATE - 520, 'Ongoing',  'Fraud involving forged cheques.'),
 (3, 1, 'CR-2025-0017', CURRENT_DATE - 350, 'Closed',   'Cyber fraud on an online marketplace.'),
 (4, 2, 'CR-2023-0388', CURRENT_DATE - 720, 'Appealed', 'Assault causing serious injury.'),
 (5, 2, 'CR-2025-0120', CURRENT_DATE - 280, 'Ongoing',  'Theft of vehicle parts.'),
 (7, 3, 'CR-2025-0302', CURRENT_DATE - 230, 'Ongoing',  'Drug possession.');

INSERT INTO case_crime (case_id, crime_id) VALUES
 (1, 2), (2, 3), (2, 7), (3, 5), (3, 3), (4, 4), (5, 1), (6, 6);

INSERT INTO court_hearing (case_id, court_id, hearing_date, hearing_result, judge_name, next_hearing_date) VALUES
 (1, 1, CURRENT_DATE - 690, 'Charges framed',     'Justice A. Qadir',  CURRENT_DATE - 640),
 (1, 1, CURRENT_DATE - 640, 'Verdict delivered',  'Justice A. Qadir',  NULL),
 (2, 1, CURRENT_DATE - 20,  'Evidence presented', 'Justice M. Hashmi', CURRENT_DATE + 5),
 (2, 1, CURRENT_DATE + 5,   NULL,                 'Justice M. Hashmi', NULL),
 (4, 3, CURRENT_DATE + 18,  NULL,                 'Justice R. Anjum',  NULL),
 (5, 2, CURRENT_DATE + 2,   NULL,                 'Judge S. Nawaz',    NULL),
 (6, 3, CURRENT_DATE + 9,   NULL,                 'Justice R. Anjum',  NULL);

INSERT INTO sentence (case_id, sentence_type, duration_months, start_date, end_date) VALUES
 (1, 'Imprisonment',          60, CURRENT_DATE - 640, CURRENT_DATE + 1185),
 (3, 'Fine and imprisonment', 12, CURRENT_DATE - 344, CURRENT_DATE + 21),
 (4, 'Imprisonment',          24, CURRENT_DATE - 710, CURRENT_DATE + 26);

INSERT INTO visitor (first_name, last_name, cnic, contact_no, address) VALUES
 ('Rashid',  'Siddiqui', '35202-1111111-1', '0321-1000001', 'House 12, Gulberg, Lahore'),
 ('Ayesha',  'Mehmood',  '35202-2222222-2', '0321-1000002', 'Street 4, Model Town, Lahore'),
 ('Tariq',   'Qureshi',  '35202-3333333-3', '0321-1000003', 'Flat 3, Johar Town, Lahore'),
 ('Naveed',  'Iqbal',    '35202-4444444-4', '0321-1000004', 'Chamber 7, District Courts, Sialkot'),
 ('Mariam',  'Raza',     '35202-5555555-5', NULL,           'Mohalla Qila, Sialkot');

INSERT INTO visit (prisoner_id, visitor_id, staff_id, visit_date, visit_time, relation, visit_status) VALUES
 (1, 1, 3, CURRENT_DATE - 12, '10:00', 'Father', 'Completed'),
 (2, 2, 3, CURRENT_DATE - 9,  '11:30', 'Spouse', 'Completed'),
 (3, 3, 4, CURRENT_DATE - 5,  '14:00', 'Father', 'Completed'),
 (4, 4, 5, CURRENT_DATE - 3,  '09:30', 'Lawyer', 'Completed'),
 (4, 5, 5, CURRENT_DATE + 1,  '10:30', 'Sister', 'Scheduled'),
 (1, 4, 3, CURRENT_DATE + 2,  '12:00', 'Lawyer', 'Scheduled'),
 (2, 2, 3, CURRENT_DATE - 1,  '15:00', 'Spouse', 'Cancelled');

INSERT INTO medical_staff (prison_id, first_name, last_name, specialization, contact_no, qualification) VALUES
 (1, 'Sana',   'Iftikhar', 'General physician', '0331-1000001', 'MBBS'),
 (1, 'Kashif', 'Naeem',    'Psychiatrist',      '0331-1000002', 'MBBS, FCPS'),
 (2, 'Hina',   'Baig',     'General physician', '0331-1000003', 'MBBS');

INSERT INTO medical_record (prisoner_id, medical_staff_id, examination_date, medical_condition, treatment, medical_notes) VALUES
 (1, 1, CURRENT_DATE - 40, 'Seasonal flu',        'Rest and antibiotics for 5 days',  'Recovered fully'),
 (2, 2, CURRENT_DATE - 30, 'Anxiety',             'Weekly counselling sessions',      NULL),
 (3, 1, CURRENT_DATE - 14, 'Back pain',           'Physiotherapy and pain relief',    'Review in 2 weeks'),
 (4, 3, CURRENT_DATE - 7,  'High blood pressure', 'Daily medication',                 'Monitor weekly'),
 (1, 1, CURRENT_DATE - 3,  'Dental infection',    'Dental referral',                  NULL);

INSERT INTO rehabilitation_program (program_name, program_type, description, start_date, end_date, program_status) VALUES
 ('Adult Literacy',     'Education',           'Basic reading and writing',            CURRENT_DATE - 420, NULL,                'Ongoing'),
 ('Carpentry Workshop', 'Vocational training', 'Furniture making skills',              CURRENT_DATE - 270, CURRENT_DATE + 90,   'Ongoing'),
 ('Anger Management',   'Counselling',         'Group counselling',                    CURRENT_DATE - 570, CURRENT_DATE - 200,  'Completed'),
 ('Computer Basics',    'Skills development',  'Using computers and the internet',     CURRENT_DATE - 60,  NULL,                'Ongoing'),
 ('Gardening Course',   'Vocational training', 'Starts next month; nobody enrolled yet', CURRENT_DATE + 30, NULL,              'Scheduled');

INSERT INTO prisoner_program (prisoner_id, program_id, enrollment_date, completion_date, participation_status, grade) VALUES
 (1, 1, CURRENT_DATE - 400, NULL,               'Enrolled',  NULL),
 (1, 2, CURRENT_DATE - 260, NULL,               'Enrolled',  NULL),
 (2, 3, CURRENT_DATE - 480, CURRENT_DATE - 210, 'Completed', 'A'),
 (4, 1, CURRENT_DATE - 400, NULL,               'Enrolled',  NULL),
 (5, 4, CURRENT_DATE - 55,  NULL,               'Enrolled',  NULL),
 (3, 4, CURRENT_DATE - 54,  NULL,               'Dropped',   NULL);

-- =====================================================================
-- MORE DATA (added so lists, searches, reports and the dashboard have plenty to show)
-- Ids continue from the first part of this file, so keep the order.
-- =====================================================================

INSERT INTO prison (prison_name, loc, prison_type, capacity, contact_no, established_date) VALUES
 ('Hillview Women Prison', 'Multan', 'Women', 350, '061-1110003', '2005-11-20');

INSERT INTO department (dept_name, description) VALUES
 ('Medical Services', 'Health care coordination'),
 ('Records and Legal', 'Case files and court liaison');

INSERT INTO court (court_name, loc, contact_no) VALUES
 ('Sessions Court Multan', 'Multan', '061-9200004'),
 ('Magistrate Court Lahore', 'Lahore', '042-9200005');

INSERT INTO crime (crime_name, crime_category, description, legal_reference) VALUES
 ('Burglary', 'Property', 'Entering a building to steal', 'Sec. 457'),
 ('Kidnapping', 'Violence', 'Taking a person against their will', 'Sec. 363'),
 ('Extortion', 'Financial', 'Obtaining money by threat', 'Sec. 384'),
 ('Smuggling', 'Narcotics', 'Carrying banned goods across borders', 'Customs Act'),
 ('Money laundering', 'Financial', 'Hiding the source of illegal money', 'AML Act 2010'),
 ('Arson', 'Property', 'Setting fire to property', 'Sec. 435'),
 ('Public disorder', 'Public order', 'Riot or breach of peace', 'Sec. 147');

INSERT INTO staff (prison_id, first_name, last_name, designation, cnic, gender, contact_no, joining_date, salary) VALUES
 (1, 'Imtiaz', 'Hussain', 'Guard', '34101-7777777-7', 'MALE', '0311-1000007', CURRENT_DATE - 1800, 64000),
 (1, 'Kamila', 'Bashir', 'Guard', '34101-8888888-8', 'FEMALE', '0311-1000008', CURRENT_DATE - 1200, 63000),
 (2, 'Zahid', 'Mir', 'Guard', '34101-9999999-9', 'MALE', '0311-1000009', CURRENT_DATE - 2200, 66000),
 (2, 'Farah', 'Naz', 'Clerk', '34101-11111110-0', 'FEMALE', '0311-1000010', CURRENT_DATE - 900, 70000),
 (3, 'Rukhsana', 'Javed', 'Warden', '34101-12222221-1', 'FEMALE', '0311-1000011', CURRENT_DATE - 3300, 175000),
 (3, 'Samina', 'Gul', 'Deputy Warden', '34101-13333332-2', 'FEMALE', '0311-1000012', CURRENT_DATE - 2600, 148000),
 (3, 'Nargis', 'Fazal', 'Guard', '34101-14444443-3', 'FEMALE', '0311-1000013', CURRENT_DATE - 1500, 64000),
 (3, 'Shazia', 'Karim', 'Guard', '34101-15555554-4', 'FEMALE', '0311-1000014', CURRENT_DATE - 700, 62000),
 (3, 'Tehmina', 'Rafiq', 'Clerk', '34101-16666665-5', 'FEMALE', '0311-1000015', CURRENT_DATE - 1100, 71000),
 (3, 'Lubna', 'Ashraf', 'Counsellor', '34101-17777776-6', 'FEMALE', '0311-1000016', CURRENT_DATE - 800, 94000);

INSERT INTO staff_assignment (staff_id, department_id, start_date, end_date, assign_status) VALUES
 (7, 4, CURRENT_DATE - 2200, CURRENT_DATE - 1800, 'Ended'),
 (7, 1, CURRENT_DATE - 1800, NULL, 'Active'),
 (8, 1, CURRENT_DATE - 1200, NULL, 'Active'),
 (9, 1, CURRENT_DATE - 2200, NULL, 'Active'),
 (10, 6, CURRENT_DATE - 900, NULL, 'Active'),
 (11, 2, CURRENT_DATE - 3300, NULL, 'Active'),
 (12, 2, CURRENT_DATE - 2600, NULL, 'Active'),
 (13, 1, CURRENT_DATE - 1500, NULL, 'Active'),
 (14, 1, CURRENT_DATE - 700, NULL, 'Active'),
 (15, 6, CURRENT_DATE - 1100, NULL, 'Active'),
 (16, 3, CURRENT_DATE - 800, NULL, 'Active');

INSERT INTO cell (prison_id, cell_no, cell_type, max_capacity, cell_status) VALUES
 (1, 103, 'Single', 1, 'Available'),
 (1, 104, 'Shared', 4, 'Available'),
 (1, 302, 'Medical', 3, 'Available'),
 (2, 4, 'Single', 1, 'Available'),
 (2, 5, 'Shared', 4, 'Available'),
 (2, 6, 'Isolation', 1, 'Maintenance'),
 (3, 1, 'Single', 1, 'Available'),
 (3, 2, 'Single', 1, 'Available'),
 (3, 3, 'Shared', 4, 'Available'),
 (3, 4, 'Shared', 4, 'Available'),
 (3, 5, 'Barrack', 10, 'Available'),
 (3, 6, 'Medical', 2, 'Available');

INSERT INTO prisoner (first_name, last_name, father_name, cnic, gender, dob, address, city, contact, reg_date) VALUES
 ('Rabia', 'Zaidi', 'Saad Abbasi', '35201-1111103-9', 'FEMALE', '1998-04-26', 'House 61, Shadman', 'Multan', '0333-2582524', CURRENT_DATE - 298),
 ('Ahmed', 'Dar', 'Junaid Khan', '35201-2345670-0', 'MALE', '1995-06-14', 'House 53, Garden Town', 'Lahore', '0330-2651177', CURRENT_DATE - 470),
 ('Ahmed', 'Zaidi', 'Junaid Zaidi', '35201-3580237-1', 'MALE', '1993-12-11', 'House 14, Shadman', 'Sialkot', '0313-4191175', CURRENT_DATE - 31),
 ('Fatima', 'Tariq', 'Waqas Lodhi', '35201-4814804-2', 'FEMALE', '1976-07-06', 'House 36, Gulshan Colony', 'Multan', '0333-2264748', CURRENT_DATE - 540),
 ('Hina', 'Sheikh', 'Noman Lodhi', '35201-6049371-3', 'FEMALE', '2003-02-02', 'House 84, Cantt Area', 'Multan', '0340-2564689', CURRENT_DATE - 331),
 ('Noman', 'Elahi', 'Saad Rana', '35201-7283938-4', 'MALE', '1978-07-16', 'House 62, Iqbal Town', 'Lahore', '0316-1983738', CURRENT_DATE - 229),
 ('Osama', 'Bhatti', 'Luqman Cheema', '35201-8518505-5', 'MALE', '1992-01-13', 'House 34, Peoples Colony', 'Lahore', '0334-8096887', CURRENT_DATE - 193),
 ('Bushra', 'Elahi', 'Pervez Dar', '35201-9753072-6', 'FEMALE', '1977-04-10', 'House 28, Garden Town', 'Multan', '0309-2022698', CURRENT_DATE - 358),
 ('Maryam', 'Bhatti', 'Osama Abbasi', '35201-0987639-7', 'FEMALE', '1971-01-19', 'House 62, Green Park', 'Multan', '0348-3641282', CURRENT_DATE - 139),
 ('Saad', 'Cheema', 'Arslan Khan', '35201-2222206-8', 'MALE', '2000-02-28', 'House 24, Model Colony', 'Sialkot', '0309-2140194', CURRENT_DATE - 85),
 ('Kashif', 'Elahi', 'Pervez Lodhi', '35201-3456773-9', 'MALE', '1993-02-19', 'House 32, Peoples Colony', 'Lahore', '0349-1666754', CURRENT_DATE - 105),
 ('Sana', 'Hashmi', 'Osama Pasha', '35201-4691340-0', 'FEMALE', '1994-11-19', 'House 73, Green Park', 'Multan', '0345-5374922', CURRENT_DATE - 410),
 ('Luqman', 'Dar', 'Yasir Hashmi', '35201-5925907-1', 'MALE', '1988-04-09', 'House 51, Garden Town', 'Sialkot', '0314-8670955', CURRENT_DATE - 196),
 ('Kashif', 'Hashmi', 'Rizwan Rana', '35201-7160474-2', 'MALE', '1972-01-15', 'House 80, Model Colony', 'Sialkot', '0341-2229110', CURRENT_DATE - 459),
 ('Umair', 'Khan', 'Arslan Naqvi', '35201-8395041-3', 'MALE', '2000-05-05', 'House 45, Gulshan Colony', 'Sialkot', '0303-7199635', CURRENT_DATE - 346),
 ('Omar', 'Naqvi', 'Pervez Lodhi', '35201-9629608-4', 'MALE', '1978-08-27', 'House 70, Iqbal Town', 'Lahore', '0329-9874152', CURRENT_DATE - 987),
 ('Waqas', 'Naqvi', 'Junaid Virk', '35201-0864175-5', 'MALE', '2003-05-22', 'House 14, Shadman', 'Lahore', '0314-2936571', CURRENT_DATE - 90),
 ('Iqra', 'Gill', 'Luqman Gill', '35201-2098742-6', 'FEMALE', '2003-03-09', 'House 37, Green Park', 'Multan', '0343-6752576', CURRENT_DATE - 593),
 ('Umair', 'Zaidi', 'Luqman Abbasi', '35201-3333309-7', 'MALE', '1984-09-16', 'House 33, Shadman', 'Sialkot', '0301-8106422', CURRENT_DATE - 505),
 ('Pervez', 'Pasha', 'Kashif Gill', '35201-4567876-8', 'MALE', '1970-01-11', 'House 99, Garden Town', 'Sialkot', '0314-3710895', CURRENT_DATE - 60),
 ('Iqra', 'Dar', 'Omar Elahi', '35201-5802443-9', 'FEMALE', '2003-12-14', 'House 72, Cantt Area', 'Multan', '0301-2262382', CURRENT_DATE - 269),
 ('Farhan', 'Sheikh', 'Yasir Dar', '35201-7037010-0', 'MALE', '2002-01-27', 'House 48, Shadman', 'Sialkot', '0348-3484601', CURRENT_DATE - 247);

INSERT INTO cell_assignment (prisoner_id, cell_id, assign_date, end_date, assign_status) VALUES
 (9, 17, CURRENT_DATE - 298, CURRENT_DATE - 175, 'Ended'),
 (10, 9, CURRENT_DATE - 470, NULL, 'Active'),
 (11, 12, CURRENT_DATE - 28, NULL, 'Active'),
 (12, 15, CURRENT_DATE - 537, CURRENT_DATE - 183, 'Ended'),
 (13, 19, CURRENT_DATE - 330, NULL, 'Active'),
 (14, 5, CURRENT_DATE - 228, NULL, 'Active'),
 (15, 1, CURRENT_DATE - 190, CURRENT_DATE - 43, 'Ended'),
 (15, 11, CURRENT_DATE - 43, NULL, 'Active'),
 (16, 15, CURRENT_DATE - 356, NULL, 'Active'),
 (17, 16, CURRENT_DATE - 139, CURRENT_DATE - 93, 'Ended'),
 (18, 13, CURRENT_DATE - 84, NULL, 'Active'),
 (19, 10, CURRENT_DATE - 105, NULL, 'Active'),
 (20, 20, CURRENT_DATE - 409, CURRENT_DATE - 141, 'Ended'),
 (20, 20, CURRENT_DATE - 95, NULL, 'Active'),
 (21, 13, CURRENT_DATE - 194, CURRENT_DATE - 68, 'Ended'),
 (22, 7, CURRENT_DATE - 458, CURRENT_DATE - 44, 'Ended'),
 (22, 13, CURRENT_DATE - 44, NULL, 'Active'),
 (23, 8, CURRENT_DATE - 344, CURRENT_DATE - 205, 'Ended'),
 (24, 1, CURRENT_DATE - 987, CURRENT_DATE - 560, 'Ended'),
 (24, 3, CURRENT_DATE - 473, NULL, 'Active'),
 (25, 9, CURRENT_DATE - 90, CURRENT_DATE - 44, 'Ended'),
 (26, 20, CURRENT_DATE - 592, NULL, 'Active'),
 (27, 6, CURRENT_DATE - 503, CURRENT_DATE - 289, 'Ended'),
 (27, 6, CURRENT_DATE - 250, NULL, 'Active'),
 (28, 13, CURRENT_DATE - 57, CURRENT_DATE - 22, 'Ended'),
 (29, 19, CURRENT_DATE - 268, NULL, 'Active'),
 (30, 13, CURRENT_DATE - 244, CURRENT_DATE - 18, 'Ended'),
 (30, 13, CURRENT_DATE - 18, NULL, 'Active');

INSERT INTO prisoner_admission (prisoner_id, prison_id, received_by, admission_date, admission_reason, admission_status, release_date, release_type) VALUES
 (9, 3, 14, CURRENT_DATE - 298, 'Convicted', 'Released', CURRENT_DATE - 175, 'Bail'),
 (10, 1, 4, CURRENT_DATE - 470, 'Convicted', 'In Custody', NULL, NULL),
 (11, 2, 10, CURRENT_DATE - 28, 'Convicted', 'In Custody', NULL, NULL),
 (12, 3, 13, CURRENT_DATE - 537, 'Remand', 'Released', CURRENT_DATE - 183, 'Parole'),
 (13, 3, 11, CURRENT_DATE - 330, 'Convicted', 'In Custody', NULL, NULL),
 (14, 1, 7, CURRENT_DATE - 228, 'Convicted', 'In Custody', NULL, NULL),
 (15, 1, 8, CURRENT_DATE - 190, 'Remand', 'In Custody', NULL, NULL),
 (16, 3, 13, CURRENT_DATE - 356, 'Convicted', 'In Custody', NULL, NULL),
 (17, 3, 13, CURRENT_DATE - 139, 'Convicted', 'Released', CURRENT_DATE - 93, 'Acquitted'),
 (18, 2, 5, CURRENT_DATE - 84, 'Convicted', 'In Custody', NULL, NULL),
 (19, 1, 4, CURRENT_DATE - 105, 'Convicted', 'In Custody', NULL, NULL),
 (20, 3, 15, CURRENT_DATE - 409, 'Convicted', 'Released', CURRENT_DATE - 141, 'Sentence completed'),
 (20, 3, 11, CURRENT_DATE - 95, 'Transfer from another prison', 'In Custody', NULL, NULL),
 (21, 2, 5, CURRENT_DATE - 194, 'Remand', 'Released', CURRENT_DATE - 68, 'Transfer'),
 (22, 2, 10, CURRENT_DATE - 458, 'Remand', 'In Custody', NULL, NULL),
 (23, 2, 9, CURRENT_DATE - 344, 'Convicted', 'Released', CURRENT_DATE - 205, 'Sentence completed'),
 (24, 1, 8, CURRENT_DATE - 987, 'Convicted', 'Released', CURRENT_DATE - 560, 'Sentence completed'),
 (24, 1, 4, CURRENT_DATE - 473, 'Remand', 'In Custody', NULL, NULL),
 (25, 1, 7, CURRENT_DATE - 90, 'Convicted', 'Released', CURRENT_DATE - 44, 'Bail'),
 (26, 3, 13, CURRENT_DATE - 592, 'Remand', 'In Custody', NULL, NULL),
 (27, 2, 10, CURRENT_DATE - 503, 'Convicted', 'Released', CURRENT_DATE - 289, 'Sentence completed'),
 (27, 2, 5, CURRENT_DATE - 250, 'Remand', 'In Custody', NULL, NULL),
 (28, 2, 9, CURRENT_DATE - 57, 'Convicted', 'Released', CURRENT_DATE - 22, 'Sentence completed'),
 (29, 3, 11, CURRENT_DATE - 268, 'Convicted', 'In Custody', NULL, NULL),
 (30, 2, 9, CURRENT_DATE - 244, 'Remand', 'In Custody', NULL, NULL);

INSERT INTO criminal_case (prisoner_id, court_id, case_no, filing_date, case_status, case_description) VALUES
 (9, 4, 'CR-2026-0401', CURRENT_DATE - 322, 'Ongoing', 'Possession of banned goods.'),
 (10, 1, 'CR-2025-0402', CURRENT_DATE - 496, 'Closed', 'Burglary at a shop.'),
 (11, 2, 'CR-2026-0403', CURRENT_DATE - 45, 'Closed', 'Extortion threats.'),
 (12, 3, 'CR-2025-0404', CURRENT_DATE - 561, 'Appealed', 'Cyber fraud using a fake account.'),
 (12, 4, 'CR-2026-0405', CURRENT_DATE - 313, 'Closed', 'Burglary at a shop.'),
 (13, 4, 'CR-2025-0406', CURRENT_DATE - 356, 'Closed', 'Burglary at a shop.'),
 (14, 5, 'CR-2026-0407', CURRENT_DATE - 245, 'Closed', 'Extortion threats.'),
 (15, 1, 'CR-2026-0408', CURRENT_DATE - 224, 'Ongoing', 'Possession of banned goods.'),
 (16, 4, 'CR-2025-0409', CURRENT_DATE - 396, 'Closed', 'Arson at a warehouse.'),
 (17, 3, 'CR-2026-0410', CURRENT_DATE - 161, 'Closed', 'Cyber fraud using a fake account.'),
 (18, 2, 'CR-2026-0411', CURRENT_DATE - 115, 'Closed', 'Extortion threats.'),
 (19, 5, 'CR-2026-0412', CURRENT_DATE - 134, 'Closed', 'Possession of banned goods.'),
 (20, 4, 'CR-2026-0413', CURRENT_DATE - 101, 'Ongoing', 'Extortion threats.'),
 (21, 2, 'CR-2026-0414', CURRENT_DATE - 202, 'Closed', 'Fraud involving false documents.'),
 (22, 3, 'CR-2025-0415', CURRENT_DATE - 476, 'Ongoing', 'Burglary at a shop.'),
 (23, 2, 'CR-2025-0416', CURRENT_DATE - 373, 'Closed', 'Fraud involving false documents.'),
 (24, 3, 'CR-2025-0417', CURRENT_DATE - 480, 'Ongoing', 'Extortion threats.'),
 (25, 5, 'CR-2026-0418', CURRENT_DATE - 112, 'Ongoing', 'Arson at a warehouse.'),
 (25, 3, 'CR-2026-0419', CURRENT_DATE - 53, 'Ongoing', 'Theft of property.'),
 (26, 4, 'CR-2025-0420', CURRENT_DATE - 609, 'Ongoing', 'Possession of banned goods.'),
 (26, 3, 'CR-2026-0421', CURRENT_DATE - 254, 'Ongoing', 'Cyber fraud using a fake account.'),
 (27, 2, 'CR-2026-0422', CURRENT_DATE - 266, 'Ongoing', 'Possession of banned goods.'),
 (28, 3, 'CR-2026-0423', CURRENT_DATE - 70, 'Appealed', 'Fraud involving false documents.'),
 (29, 4, 'CR-2026-0424', CURRENT_DATE - 276, 'Closed', 'Burglary at a shop.'),
 (30, 3, 'CR-2026-0425', CURRENT_DATE - 277, 'Ongoing', 'Extortion threats.');

INSERT INTO case_crime (case_id, crime_id) VALUES
 (7, 11),
 (8, 10),
 (9, 9),
 (10, 12),
 (10, 5),
 (11, 4),
 (11, 7),
 (12, 13),
 (13, 7),
 (13, 4),
 (14, 8),
 (15, 5),
 (15, 13),
 (16, 2),
 (16, 3),
 (16, 13),
 (17, 13),
 (17, 10),
 (18, 4),
 (18, 5),
 (19, 14),
 (20, 1),
 (20, 13),
 (20, 14),
 (21, 3),
 (21, 10),
 (22, 12),
 (22, 11),
 (22, 4),
 (23, 6),
 (23, 2),
 (23, 9),
 (24, 7),
 (24, 12),
 (25, 14),
 (25, 6),
 (26, 7),
 (26, 8),
 (26, 9),
 (27, 9),
 (27, 14),
 (28, 8),
 (28, 5),
 (28, 12),
 (29, 10),
 (30, 4),
 (31, 10),
 (31, 14);

INSERT INTO court_hearing (case_id, court_id, hearing_date, hearing_result, judge_name, next_hearing_date) VALUES
 (7, 4, CURRENT_DATE - 206, 'Charges framed', 'Judge F. Rehman', CURRENT_DATE - 170),
 (7, 4, CURRENT_DATE - 170, 'Arguments heard', 'Justice R. Anjum', CURRENT_DATE + 3),
 (7, 4, CURRENT_DATE + 3, NULL, 'Justice N. Ijaz', NULL),
 (8, 1, CURRENT_DATE - 307, 'Adjourned', 'Justice R. Anjum', CURRENT_DATE - 57),
 (8, 1, CURRENT_DATE - 57, 'Verdict reserved', 'Judge F. Rehman', CURRENT_DATE - 21),
 (8, 1, CURRENT_DATE - 21, 'Verdict delivered', 'Justice R. Anjum', NULL),
 (9, 2, CURRENT_DATE - 29, 'Charges framed', 'Justice N. Ijaz', CURRENT_DATE - 25),
 (9, 2, CURRENT_DATE - 25, 'Verdict delivered', 'Justice R. Anjum', NULL),
 (10, 3, CURRENT_DATE - 432, 'Adjourned', 'Justice N. Ijaz', CURRENT_DATE - 198),
 (10, 3, CURRENT_DATE - 198, 'Verdict reserved', 'Justice M. Hashmi', CURRENT_DATE + 6),
 (10, 3, CURRENT_DATE + 6, NULL, 'Judge T. Bokhari', NULL),
 (11, 4, CURRENT_DATE - 240, 'Witness examined', 'Judge S. Nawaz', CURRENT_DATE - 228),
 (11, 4, CURRENT_DATE - 228, 'Verdict reserved', 'Justice M. Hashmi', CURRENT_DATE - 111),
 (11, 4, CURRENT_DATE - 111, 'Verdict delivered', 'Justice N. Ijaz', NULL),
 (12, 4, CURRENT_DATE - 77, 'Charges framed', 'Justice M. Hashmi', CURRENT_DATE - 14),
 (12, 4, CURRENT_DATE - 14, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (13, 5, CURRENT_DATE - 178, 'Charges framed', 'Judge F. Rehman', CURRENT_DATE - 169),
 (13, 5, CURRENT_DATE - 169, 'Verdict delivered', 'Judge F. Rehman', NULL),
 (14, 1, CURRENT_DATE - 207, 'Witness examined', 'Judge T. Bokhari', CURRENT_DATE - 120),
 (14, 1, CURRENT_DATE - 120, 'Witness examined', 'Justice R. Anjum', CURRENT_DATE + 6),
 (14, 1, CURRENT_DATE + 6, NULL, 'Judge F. Rehman', NULL),
 (15, 4, CURRENT_DATE - 328, 'Witness examined', 'Judge S. Nawaz', CURRENT_DATE - 143),
 (15, 4, CURRENT_DATE - 143, 'Verdict delivered', 'Justice N. Ijaz', NULL),
 (16, 3, CURRENT_DATE - 100, 'Verdict reserved', 'Justice M. Hashmi', CURRENT_DATE - 41),
 (16, 3, CURRENT_DATE - 41, 'Verdict delivered', 'Justice A. Qadir', NULL),
 (17, 2, CURRENT_DATE - 111, 'Verdict delivered', 'Judge F. Rehman', NULL),
 (18, 5, CURRENT_DATE - 126, 'Verdict reserved', 'Justice N. Ijaz', CURRENT_DATE - 101),
 (18, 5, CURRENT_DATE - 101, 'Adjourned', 'Justice N. Ijaz', CURRENT_DATE - 88),
 (18, 5, CURRENT_DATE - 88, 'Evidence presented', 'Judge F. Rehman', CURRENT_DATE - 9),
 (18, 5, CURRENT_DATE - 9, 'Verdict delivered', 'Judge S. Nawaz', NULL),
 (19, 4, CURRENT_DATE - 50, 'Evidence presented', 'Judge S. Nawaz', CURRENT_DATE - 35),
 (19, 4, CURRENT_DATE - 35, 'Arguments heard', 'Justice R. Anjum', CURRENT_DATE - 25),
 (19, 4, CURRENT_DATE - 25, 'Adjourned', 'Justice R. Anjum', CURRENT_DATE - 8),
 (19, 4, CURRENT_DATE - 8, 'Adjourned', 'Justice R. Anjum', CURRENT_DATE + 3),
 (19, 4, CURRENT_DATE + 3, NULL, 'Judge F. Rehman', NULL),
 (20, 2, CURRENT_DATE - 53, 'Witness examined', 'Justice M. Hashmi', CURRENT_DATE - 7),
 (20, 2, CURRENT_DATE - 7, 'Verdict delivered', 'Justice M. Hashmi', NULL),
 (21, 3, CURRENT_DATE - 400, 'Arguments heard', 'Justice A. Qadir', CURRENT_DATE + 2),
 (21, 3, CURRENT_DATE + 2, NULL, 'Judge T. Bokhari', NULL),
 (22, 2, CURRENT_DATE - 358, 'Verdict delivered', 'Judge F. Rehman', NULL),
 (23, 3, CURRENT_DATE - 436, 'Charges framed', 'Judge S. Nawaz', CURRENT_DATE - 217),
 (23, 3, CURRENT_DATE - 217, 'Arguments heard', 'Justice N. Ijaz', CURRENT_DATE - 8),
 (23, 3, CURRENT_DATE - 8, 'Adjourned', 'Justice N. Ijaz', CURRENT_DATE + 4),
 (23, 3, CURRENT_DATE + 4, NULL, 'Justice M. Hashmi', NULL),
 (24, 5, CURRENT_DATE - 108, 'Arguments heard', 'Judge S. Nawaz', CURRENT_DATE - 43),
 (24, 5, CURRENT_DATE - 43, 'Evidence presented', 'Judge F. Rehman', CURRENT_DATE - 33),
 (24, 5, CURRENT_DATE - 33, 'Adjourned', 'Judge T. Bokhari', CURRENT_DATE + 1),
 (24, 5, CURRENT_DATE + 1, NULL, 'Judge T. Bokhari', NULL),
 (25, 3, CURRENT_DATE - 33, 'Arguments heard', 'Justice R. Anjum', CURRENT_DATE - 15),
 (25, 3, CURRENT_DATE - 15, 'Arguments heard', 'Judge T. Bokhari', CURRENT_DATE + 30),
 (25, 3, CURRENT_DATE + 30, NULL, 'Justice N. Ijaz', NULL),
 (26, 4, CURRENT_DATE - 504, 'Charges framed', 'Justice A. Qadir', CURRENT_DATE - 489),
 (26, 4, CURRENT_DATE - 489, 'Arguments heard', 'Justice M. Hashmi', CURRENT_DATE + 36),
 (26, 4, CURRENT_DATE + 36, NULL, 'Judge S. Nawaz', NULL),
 (27, 3, CURRENT_DATE - 192, 'Arguments heard', 'Justice N. Ijaz', CURRENT_DATE - 142),
 (27, 3, CURRENT_DATE - 142, 'Adjourned', 'Justice R. Anjum', CURRENT_DATE - 110),
 (27, 3, CURRENT_DATE - 110, 'Arguments heard', 'Justice R. Anjum', CURRENT_DATE + 29),
 (27, 3, CURRENT_DATE + 29, NULL, 'Justice M. Hashmi', NULL),
 (28, 2, CURRENT_DATE - 153, 'Arguments heard', 'Justice M. Hashmi', CURRENT_DATE - 101),
 (28, 2, CURRENT_DATE - 101, 'Arguments heard', 'Justice A. Qadir', CURRENT_DATE - 53),
 (28, 2, CURRENT_DATE - 53, 'Verdict reserved', 'Judge T. Bokhari', CURRENT_DATE + 22),
 (28, 2, CURRENT_DATE + 22, NULL, 'Justice M. Hashmi', NULL),
 (29, 3, CURRENT_DATE - 63, 'Evidence presented', 'Justice A. Qadir', CURRENT_DATE - 62),
 (29, 3, CURRENT_DATE - 62, 'Arguments heard', 'Judge F. Rehman', CURRENT_DATE - 58),
 (29, 3, CURRENT_DATE - 58, 'Adjourned', 'Justice A. Qadir', CURRENT_DATE + 29),
 (29, 3, CURRENT_DATE + 29, NULL, 'Judge F. Rehman', NULL),
 (30, 4, CURRENT_DATE - 215, 'Verdict delivered', 'Judge T. Bokhari', NULL),
 (31, 3, CURRENT_DATE - 52, 'Evidence presented', 'Justice N. Ijaz', CURRENT_DATE + 56),
 (31, 3, CURRENT_DATE + 56, NULL, 'Justice M. Hashmi', NULL);

INSERT INTO sentence (case_id, sentence_type, duration_months, start_date, end_date) VALUES
 (8, 'Probation', 16, CURRENT_DATE - 470, CURRENT_DATE + 16),
 (9, 'Imprisonment', 45, CURRENT_DATE - 28, CURRENT_DATE + 1336),
 (10, 'Probation', 12, CURRENT_DATE - 537, CURRENT_DATE - 183),
 (12, 'Imprisonment', 55, CURRENT_DATE - 330, CURRENT_DATE + 1311),
 (13, 'Imprisonment', 8, CURRENT_DATE - 228, CURRENT_DATE + 27),
 (15, 'Fine and imprisonment', 12, CURRENT_DATE - 356, CURRENT_DATE + 10),
 (17, 'Fine and imprisonment', 4, CURRENT_DATE - 84, CURRENT_DATE + 21),
 (18, 'Probation', 14, CURRENT_DATE - 105, CURRENT_DATE + 321),
 (20, 'Imprisonment', 4, CURRENT_DATE - 194, CURRENT_DATE - 68),
 (22, 'Fine and imprisonment', 5, CURRENT_DATE - 344, CURRENT_DATE - 205),
 (29, 'Imprisonment', 1, CURRENT_DATE - 57, CURRENT_DATE - 22),
 (30, 'Probation', 10, CURRENT_DATE - 268, CURRENT_DATE + 22);

INSERT INTO visitor (first_name, last_name, cnic, contact_no, address) VALUES
 ('Naseem', 'Butt', '35202-4074068-6', '0320-1000000', 'House 3, Model Colony'),
 ('Shabana', 'Cheema', '35202-6419746-7', '0321-1007311', 'House 4, Iqbal Town'),
 ('Akram', 'Dar', '35202-8765424-8', '0322-1014622', 'House 5, Cantt Area'),
 ('Rubab', 'Gill', '35202-1111102-9', '0323-1021933', 'House 6, Green Park'),
 ('Tahira', 'Hashmi', '35202-3456780-0', '0324-1029244', 'House 7, Cantt Area'),
 ('Munir', 'Khan', '35202-5802458-1', '0325-1036555', 'House 8, Garden Town'),
 ('Sajid', 'Malik', '35202-8148136-2', '0326-1043866', 'House 9, Iqbal Town'),
 ('Rehana', 'Rana', '35202-0493814-3', '0327-1051177', 'House 10, Cantt Area'),
 ('Anwar', 'Sheikh', '35202-2839492-4', '0328-1058488', 'House 11, Gulshan Colony'),
 ('Gulnaz', 'Virk', '35202-5185170-5', '0329-1065799', 'House 12, Shadman'),
 ('Habib', 'Zaidi', '35202-7530848-6', '0320-1073110', 'House 13, Peoples Colony'),
 ('Parveen', 'Abbasi', '35202-9876526-7', '0321-1080421', 'House 14, Civil Lines'),
 ('Idrees', 'Bhatti', '35202-2222204-8', '0322-1087732', 'House 15, Peoples Colony'),
 ('Khalida', 'Lodhi', '35202-4567882-9', '0323-1095043', 'House 16, Model Colony'),
 ('Latif', 'Naqvi', '35202-6913560-0', '0324-1102354', 'House 17, Gulshan Colony');

INSERT INTO visit (prisoner_id, visitor_id, staff_id, visit_date, visit_time, relation, visit_status) VALUES
 (10, 20, 7, CURRENT_DATE - 40, '16:00', 'Friend', 'Completed'),
 (13, 9, 15, CURRENT_DATE - 52, '16:00', 'Uncle', 'Completed'),
 (13, 11, 14, CURRENT_DATE - 56, '09:00', 'Sister', 'Completed'),
 (13, 19, 11, CURRENT_DATE - 74, '13:00', 'Brother', 'Cancelled'),
 (29, 9, 13, CURRENT_DATE - 57, '15:30', 'Mother', 'Completed'),
 (29, 11, 14, CURRENT_DATE - 53, '10:00', 'Son', 'Completed'),
 (19, 13, 3, CURRENT_DATE + 10, '16:00', 'Son', 'Scheduled'),
 (19, 13, 3, CURRENT_DATE - 15, '16:30', 'Father', 'Completed'),
 (3, 16, 8, CURRENT_DATE - 80, '09:00', 'Spouse', 'Completed'),
 (30, 15, 10, CURRENT_DATE - 37, '16:00', 'Father', 'Completed'),
 (30, 8, 10, CURRENT_DATE - 78, '11:30', 'Lawyer', 'Cancelled'),
 (30, 3, 5, CURRENT_DATE - 53, '10:30', 'Mother', 'Completed'),
 (11, 10, 10, CURRENT_DATE + 16, '13:30', 'Friend', 'Scheduled'),
 (11, 15, 10, CURRENT_DATE - 8, '11:30', 'Sister', 'Cancelled'),
 (11, 5, 5, CURRENT_DATE - 17, '13:30', 'Son', 'Cancelled'),
 (16, 10, 14, CURRENT_DATE - 1, '16:00', 'Friend', 'Completed'),
 (16, 11, 15, CURRENT_DATE - 45, '16:30', 'Sister', 'Completed'),
 (16, 19, 15, CURRENT_DATE - 31, '12:30', 'Father', 'Cancelled'),
 (26, 13, 13, CURRENT_DATE + 13, '16:00', 'Brother', 'Scheduled'),
 (26, 11, 11, CURRENT_DATE - 76, '16:00', 'Lawyer', 'Completed'),
 (14, 14, 4, CURRENT_DATE - 19, '10:30', 'Spouse', 'Completed'),
 (14, 13, 3, CURRENT_DATE - 89, '14:30', 'Son', 'Completed'),
 (27, 18, 5, CURRENT_DATE + 16, '10:00', 'Spouse', 'Scheduled'),
 (27, 14, 5, CURRENT_DATE - 12, '10:30', 'Brother', 'Cancelled'),
 (27, 2, 9, CURRENT_DATE + 1, '09:30', 'Son', 'Scheduled'),
 (18, 17, 9, CURRENT_DATE - 32, '11:00', 'Brother', 'Completed'),
 (18, 20, 10, CURRENT_DATE - 49, '12:30', 'Uncle', 'Completed'),
 (4, 9, 9, CURRENT_DATE - 82, '13:00', 'Friend', 'Completed'),
 (8, 3, 9, CURRENT_DATE + 6, '14:30', 'Daughter', 'Scheduled'),
 (8, 10, 5, CURRENT_DATE + 15, '15:30', 'Mother', 'Scheduled'),
 (2, 19, 7, CURRENT_DATE - 46, '13:00', 'Daughter', 'Completed'),
 (5, 2, 10, CURRENT_DATE - 88, '16:30', 'Sister', 'Completed'),
 (5, 8, 10, CURRENT_DATE - 46, '12:30', 'Brother', 'Completed'),
 (22, 2, 9, CURRENT_DATE - 81, '16:00', 'Uncle', 'Completed'),
 (22, 3, 9, CURRENT_DATE - 17, '14:30', 'Brother', 'Completed'),
 (22, 12, 10, CURRENT_DATE - 70, '13:00', 'Spouse', 'Completed'),
 (7, 11, 3, CURRENT_DATE - 38, '16:00', 'Brother', 'Cancelled'),
 (7, 13, 7, CURRENT_DATE + 8, '10:30', 'Father', 'Scheduled'),
 (24, 12, 7, CURRENT_DATE - 59, '15:30', 'Mother', 'Completed'),
 (24, 1, 7, CURRENT_DATE + 16, '12:00', 'Friend', 'Scheduled'),
 (1, 4, 4, CURRENT_DATE - 53, '09:00', 'Spouse', 'Completed'),
 (1, 4, 4, CURRENT_DATE - 15, '11:30', 'Friend', 'Cancelled'),
 (1, 18, 8, CURRENT_DATE - 90, '11:30', 'Mother', 'Completed');

INSERT INTO medical_staff (prison_id, first_name, last_name, specialization, contact_no, qualification) VALUES
 (2, 'Asif', 'Rauf', 'Dentist', '0331-1000004', 'BDS'),
 (3, 'Nazia', 'Mushtaq', 'Gynaecologist', '0331-1000005', 'MBBS, FCPS'),
 (3, 'Ayub', 'Zafar', 'General physician', '0331-1000006', 'MBBS');

INSERT INTO medical_record (prisoner_id, medical_staff_id, examination_date, medical_condition, treatment, medical_notes) VALUES
 (20, 5, CURRENT_DATE - 7, 'Headache', 'Pain relief and rest', 'Referred to hospital'),
 (27, 3, CURRENT_DATE - 101, 'High blood pressure', 'Daily medication', 'Monitor weekly'),
 (27, 3, CURRENT_DATE - 107, 'High blood pressure', 'Daily medication', 'Referred to hospital'),
 (18, 3, CURRENT_DATE - 30, 'Eye irritation', 'Eye drops', 'Review in 2 weeks'),
 (11, 3, CURRENT_DATE - 9, 'Eye irritation', 'Eye drops', 'Referred to hospital'),
 (2, 2, CURRENT_DATE - 103, 'Skin infection', 'Antibiotic cream', NULL),
 (15, 1, CURRENT_DATE - 17, 'Headache', 'Pain relief and rest', NULL),
 (8, 4, CURRENT_DATE - 3, 'High blood pressure', 'Daily medication', NULL),
 (8, 3, CURRENT_DATE - 17, 'Diabetes check', 'Diet plan and insulin review', NULL),
 (10, 1, CURRENT_DATE - 96, 'Stomach infection', 'Oral rehydration and medicine', NULL),
 (10, 2, CURRENT_DATE - 100, 'Asthma', 'Inhaler prescribed', 'Review in 2 weeks'),
 (19, 1, CURRENT_DATE - 79, 'Asthma', 'Inhaler prescribed', NULL),
 (4, 3, CURRENT_DATE - 8, 'Asthma', 'Inhaler prescribed', 'Recovered fully'),
 (4, 4, CURRENT_DATE - 88, 'Dental pain', 'Dental treatment', NULL),
 (7, 1, CURRENT_DATE - 116, 'Asthma', 'Inhaler prescribed', NULL),
 (7, 1, CURRENT_DATE - 9, 'Anxiety', 'Counselling sessions', NULL),
 (24, 2, CURRENT_DATE - 49, 'Eye irritation', 'Eye drops', 'Monitor weekly'),
 (24, 2, CURRENT_DATE - 59, 'Stomach infection', 'Oral rehydration and medicine', 'Monitor weekly'),
 (22, 3, CURRENT_DATE - 110, 'Back pain', 'Physiotherapy', NULL),
 (22, 3, CURRENT_DATE - 56, 'Headache', 'Pain relief and rest', 'Recovered fully'),
 (26, 6, CURRENT_DATE - 106, 'Dental pain', 'Dental treatment', 'Recovered fully'),
 (13, 5, CURRENT_DATE - 41, 'Dental pain', 'Dental treatment', 'Recovered fully'),
 (13, 6, CURRENT_DATE - 48, 'Anxiety', 'Counselling sessions', NULL),
 (1, 1, CURRENT_DATE - 107, 'Back pain', 'Physiotherapy', NULL),
 (1, 2, CURRENT_DATE - 13, 'Back pain', 'Physiotherapy', NULL),
 (16, 5, CURRENT_DATE - 76, 'Skin infection', 'Antibiotic cream', 'Monitor weekly'),
 (16, 6, CURRENT_DATE - 86, 'Stomach infection', 'Oral rehydration and medicine', NULL),
 (3, 2, CURRENT_DATE - 112, 'Anxiety', 'Counselling sessions', NULL),
 (3, 2, CURRENT_DATE - 77, 'Seasonal flu', 'Rest and fluids', 'Review in 2 weeks'),
 (14, 1, CURRENT_DATE - 20, 'Back pain', 'Physiotherapy', NULL),
 (14, 1, CURRENT_DATE - 109, 'Asthma', 'Inhaler prescribed', NULL),
 (30, 4, CURRENT_DATE - 15, 'Stomach infection', 'Oral rehydration and medicine', 'Referred to hospital'),
 (30, 3, CURRENT_DATE - 104, 'Diabetes check', 'Diet plan and insulin review', 'Recovered fully'),
 (29, 6, CURRENT_DATE - 4, 'Eye irritation', 'Eye drops', NULL),
 (5, 4, CURRENT_DATE - 45, 'Diabetes check', 'Diet plan and insulin review', NULL),
 (5, 3, CURRENT_DATE - 73, 'Skin infection', 'Antibiotic cream', NULL);

INSERT INTO rehabilitation_program (program_name, program_type, description, start_date, end_date, program_status) VALUES
 ('Tailoring Course', 'Vocational training', 'Stitching and garment making', CURRENT_DATE - 150, NULL, 'Ongoing'),
 ('Substance Abuse Counselling', 'Counselling', 'Group and individual sessions', CURRENT_DATE - 200, NULL, 'Ongoing'),
 ('Financial Literacy', 'Education', 'Budgeting and basic accounts', CURRENT_DATE - 400, CURRENT_DATE - 250, 'Completed'),
 ('Art Therapy', 'Counselling', 'Cancelled: instructor left', CURRENT_DATE - 100, CURRENT_DATE - 90, 'Cancelled');

INSERT INTO prisoner_program (prisoner_id, program_id, enrollment_date, completion_date, participation_status, grade) VALUES
 (3, 8, CURRENT_DATE - 51, CURRENT_DATE - 48, 'Completed', 'C'),
 (3, 1, CURRENT_DATE - 115, NULL, 'Enrolled', NULL),
 (4, 4, CURRENT_DATE - 85, NULL, 'Enrolled', NULL),
 (5, 7, CURRENT_DATE - 157, NULL, 'Enrolled', NULL),
 (11, 1, CURRENT_DATE - 13, NULL, 'Enrolled', NULL),
 (11, 8, CURRENT_DATE - 18, CURRENT_DATE - 8, 'Completed', 'C'),
 (13, 6, CURRENT_DATE - 144, NULL, 'Enrolled', NULL),
 (14, 1, CURRENT_DATE - 115, NULL, 'Enrolled', NULL),
 (14, 4, CURRENT_DATE - 178, NULL, 'Enrolled', NULL),
 (15, 7, CURRENT_DATE - 175, NULL, 'Enrolled', NULL),
 (18, 7, CURRENT_DATE - 12, NULL, 'Enrolled', NULL),
 (19, 2, CURRENT_DATE - 103, NULL, 'Enrolled', NULL),
 (20, 4, CURRENT_DATE - 46, NULL, 'Enrolled', NULL),
 (22, 8, CURRENT_DATE - 225, CURRENT_DATE - 45, 'Completed', 'A'),
 (24, 7, CURRENT_DATE - 122, NULL, 'Enrolled', NULL),
 (26, 4, CURRENT_DATE - 208, NULL, 'Dropped', NULL),
 (26, 1, CURRENT_DATE - 26, NULL, 'Enrolled', NULL),
 (27, 1, CURRENT_DATE - 225, NULL, 'Enrolled', NULL),
 (29, 7, CURRENT_DATE - 212, CURRENT_DATE - 107, 'Completed', 'B');

