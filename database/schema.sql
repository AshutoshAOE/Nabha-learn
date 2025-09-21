-- Create quiz_results table
CREATE TABLE quiz_results (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    score INTEGER NOT NULL CHECK (score >= 0),
    total_questions INTEGER NOT NULL CHECK (total_questions > 0),
    category TEXT -- Optional category field for different types of quizzes
);

-- Create typing_results table
CREATE TABLE typing_results (
    id UUID DEFAULT gen_random_uuid() PRIMARY KEY,
    created_at TIMESTAMPTZ DEFAULT NOW(),
    user_id UUID REFERENCES auth.users(id) NOT NULL,
    wpm INTEGER NOT NULL CHECK (wpm >= 0),
    accuracy INTEGER NOT NULL CHECK (accuracy >= 0 AND accuracy <= 100),
    sentence_id UUID -- Optional reference to the sentence that was typed
);

-- Enable Row Level Security
ALTER TABLE quiz_results ENABLE ROW LEVEL SECURITY;
ALTER TABLE typing_results ENABLE ROW LEVEL SECURITY;

-- Create policies for quiz_results
CREATE POLICY "Users can insert their own quiz results"
    ON quiz_results
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view their own quiz results"
    ON quiz_results
    FOR SELECT
    USING (auth.uid() = user_id);

-- Create policies for typing_results
CREATE POLICY "Users can insert their own typing results"
    ON typing_results
    FOR INSERT
    WITH CHECK (auth.uid() = user_id);

CREATE POLICY "Users can view their own typing results"
    ON typing_results
    FOR SELECT
    USING (auth.uid() = user_id);

-- Create indexes for better query performance
CREATE INDEX quiz_results_user_id_idx ON quiz_results(user_id);
CREATE INDEX quiz_results_created_at_idx ON quiz_results(created_at DESC);
CREATE INDEX typing_results_user_id_idx ON typing_results(user_id);
CREATE INDEX typing_results_created_at_idx ON typing_results(created_at DESC);