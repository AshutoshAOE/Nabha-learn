-- Step 5: Create Indexes and Grant Permissions
-- Run this fifth in Supabase SQL Editor

-- Modules indexes
CREATE INDEX modules_created_by_idx ON modules(created_by);
CREATE INDEX modules_subject_idx ON modules(subject);
CREATE INDEX modules_difficulty_idx ON modules(difficulty_level);
CREATE INDEX modules_is_published_idx ON modules(is_published);
CREATE INDEX modules_created_at_idx ON modules(created_at DESC);

-- Quiz questions indexes
CREATE INDEX quiz_questions_module_id_idx ON quiz_questions(module_id);
CREATE INDEX quiz_questions_category_idx ON quiz_questions(category);
CREATE INDEX quiz_questions_difficulty_idx ON quiz_questions(difficulty_level);
CREATE INDEX quiz_questions_question_order_idx ON quiz_questions(module_id, question_order);
CREATE INDEX quiz_questions_is_active_idx ON quiz_questions(is_active);
CREATE INDEX quiz_questions_created_at_idx ON quiz_questions(created_at DESC);

-- Grant permissions
GRANT ALL ON modules TO authenticated;
GRANT ALL ON quiz_questions TO authenticated;
