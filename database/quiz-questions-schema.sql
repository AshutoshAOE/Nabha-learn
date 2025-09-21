-- Create quiz_questions table
CREATE TABLE quiz_questions (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    question_en TEXT NOT NULL,
    question_pa TEXT,
    options_en JSONB NOT NULL, -- Array of options in English
    options_pa JSONB, -- Array of options in Punjabi
    correct_answer_en TEXT NOT NULL,
    correct_answer_pa TEXT,
    category TEXT DEFAULT 'general',
    difficulty_level TEXT DEFAULT 'beginner' CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
    explanation_en TEXT,
    explanation_pa TEXT,
    image_url TEXT -- Optional image for the question
);

-- Create typing_sentences table
CREATE TABLE typing_sentences (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    updated_at TIMESTAMPTZ DEFAULT NOW(),
    sentence_en TEXT NOT NULL,
    sentence_pa TEXT,
    difficulty_level TEXT DEFAULT 'beginner' CHECK (difficulty_level IN ('beginner', 'intermediate', 'advanced')),
    category TEXT DEFAULT 'general'
);

-- Enable Row Level Security
ALTER TABLE quiz_questions ENABLE ROW LEVEL SECURITY;
ALTER TABLE typing_sentences ENABLE ROW LEVEL SECURITY;

-- Create policies for quiz_questions (public read access for all authenticated users)
CREATE POLICY "Authenticated users can view quiz questions"
    ON quiz_questions
    FOR SELECT
    TO authenticated
    USING (true);

-- Create policies for typing_sentences (public read access for all authenticated users)
CREATE POLICY "Authenticated users can view typing sentences"
    ON typing_sentences
    FOR SELECT
    TO authenticated
    USING (true);

-- Create indexes for better query performance
CREATE INDEX quiz_questions_category_idx ON quiz_questions(category);
CREATE INDEX quiz_questions_difficulty_idx ON quiz_questions(difficulty_level);
CREATE INDEX quiz_questions_created_at_idx ON quiz_questions(created_at DESC);
CREATE INDEX typing_sentences_difficulty_idx ON typing_sentences(difficulty_level);
CREATE INDEX typing_sentences_category_idx ON typing_sentences(category);
CREATE INDEX typing_sentences_created_at_idx ON typing_sentences(created_at DESC);

-- Insert some sample quiz questions
INSERT INTO quiz_questions (question_en, question_pa, options_en, options_pa, correct_answer_en, correct_answer_pa, category, difficulty_level, explanation_en, explanation_pa) VALUES
('What is the capital of France?', 'ਫਰਾਂਸ ਦੀ ਰਾਜਧਾਨੀ ਕੀ ਹੈ?', '["Paris", "London", "Berlin", "Madrid"]', '["ਪੈਰਿਸ", "ਲੰਡਨ", "ਬਰਲਿਨ", "ਮੈਡ੍ਰਿਡ"]', 'Paris', 'ਪੈਰਿਸ', 'geography', 'beginner', 'Paris is the capital and largest city of France.', 'ਪੈਰਿਸ ਫਰਾਂਸ ਦੀ ਰਾਜਧਾਨੀ ਅਤੇ ਸਭ ਤੋਂ ਵੱਡਾ ਸ਼ਹਿਰ ਹੈ।'),
('Which planet is known as the Red Planet?', 'ਕਿਹੜਾ ਗ੍ਰਹਿ ਲਾਲ ਗ੍ਰਹਿ ਵਜੋਂ ਜਾਣਿਆ ਜਾਂਦਾ ਹੈ?', '["Venus", "Mars", "Jupiter", "Saturn"]', '["ਵੀਨਸ", "ਮੰਗਲ", "ਬ੍ਰਹਸਪਤੀ", "ਸ਼ਨੀ"]', 'Mars', 'ਮੰਗਲ', 'science', 'beginner', 'Mars appears red due to iron oxide (rust) on its surface.', 'ਮੰਗਲ ਗ੍ਰਹਿ ਆਪਣੀ ਸਤ੍ਹਾ ਤੇ ਲੋਹੇ ਦੇ ਆਕਸਾਈਡ (ਜੰਗ) ਦੇ ਕਾਰਨ ਲਾਲ ਦਿਖਾਈ ਦਿੰਦਾ ਹੈ।'),
('What is 2 + 2?', '2 + 2 ਕੀ ਹੈ?', '["3", "4", "5", "6"]', '["3", "4", "5", "6"]', '4', '4', 'mathematics', 'beginner', 'Basic addition: 2 + 2 equals 4.', 'ਬੁਨਿਆਦੀ ਜੋੜ: 2 + 2 = 4।'),
('Who wrote "Romeo and Juliet"?', 'ਕਿਸ ਨੇ "ਰੋਮੀਓ ਅਤੇ ਜੂਲੀਅਟ" ਲਿਖੀ ਹੈ?', '["Charles Dickens", "William Shakespeare", "Jane Austen", "Mark Twain"]', '["ਚਾਰਲਸ ਡਿਕਨਜ਼", "ਵਿਲੀਅਮ ਸ਼ੇਕਸਪੀਅਰ", "ਜੇਨ ਆਸਟਨ", "ਮਾਰਕ ਟਵੇਨ"]', 'William Shakespeare', 'ਵਿਲੀਅਮ ਸ਼ੇਕਸਪੀਅਰ', 'literature', 'intermediate', 'William Shakespeare wrote this famous tragedy in the late 16th century.', 'ਵਿਲੀਅਮ ਸ਼ੇਕਸਪੀਅਰ ਨੇ ਇਸ ਮਸ਼ਹੂਰ ਤ੍ਰਾਸਦੀ ਨੂੰ 16ਵੀਂ ਸਦੀ ਦੇ ਅੰਤ ਵਿੱਚ ਲਿਖਿਆ ਸੀ।');

-- Insert some sample typing sentences
INSERT INTO typing_sentences (sentence_en, sentence_pa, difficulty_level, category) VALUES
('The quick brown fox jumps over the lazy dog.', 'ਤੇਜ਼ ਭੂਰੀ ਲੂੰਬੜੀ ਸੁਸਤ ਕੁੱਤੇ ਦੇ ਉੱਪਰ ਛਾਲ ਮਾਰਦੀ ਹੈ।', 'beginner', 'pangram'),
('Practice makes perfect.', 'ਅਭਿਆਸ ਸੰਪੂਰਨ ਬਣਾਉਂਦਾ ਹੈ।', 'beginner', 'proverb'),
('Education is the most powerful weapon which you can use to change the world.', 'ਸਿੱਖਿਆ ਸਭ ਤੋਂ ਸ਼ਕਤੀਸ਼ਾਲੀ ਹਥਿਆਰ ਹੈ ਜਿਸ ਨਾਲ ਤੁਸੀਂ ਦੁਨੀਆ ਨੂੰ ਬਦਲ ਸਕਦੇ ਹੋ।', 'intermediate', 'quote'),
('Technology is best when it brings people together.', 'ਟੈਕਨੋਲੋਜੀ ਉਦੋਂ ਸਭ ਤੋਂ ਵਧੀਆ ਹੁੰਦੀ ਹੈ ਜਦੋਂ ਇਹ ਲੋਕਾਂ ਨੂੰ ਇਕੱਠੇ ਲਿਆਉਂਦੀ ਹੈ।', 'intermediate', 'technology'),
('A journey of a thousand miles begins with a single step.', 'ਹਜ਼ਾਰਾਂ ਮੀਲ ਦੀ ਯਾਤਰਾ ਇੱਕ ਕਦਮ ਨਾਲ ਸ਼ੁਰੂ ਹੁੰਦੀ ਹੈ।', 'intermediate', 'proverb'),
('The only way to do great work is to love what you do.', 'ਵਧੀਆ ਕੰਮ ਕਰਨ ਦਾ ਇੱਕੋ ਇੱਕ ਤਰੀਕਾ ਇਹ ਹੈ ਕਿ ਤੁਸੀਂ ਜੋ ਕਰਦੇ ਹੋ ਉਸ ਨੂੰ ਪਿਆਰ ਕਰੋ।', 'advanced', 'motivation');
