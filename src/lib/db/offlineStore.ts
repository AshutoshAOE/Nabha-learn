import { openDB, type DBSchema, type IDBPDatabase } from 'idb';

interface NabhaDBSchema extends DBSchema {
    'typing_sentences': {
        key: string;
        value: {
            id: string;
            sentence_en: string;
            sentence_pa: string;
            difficulty_level: string;
            created_at: string;
        };
    };
    'quiz_questions': {
        key: string;
        value: {
            id: string;
            question: string;
            options: string[];
            correct_answer: string;
            category: string;
        };
    };
}

let db: IDBPDatabase<NabhaDBSchema>;

export async function initDB() {
    db = await openDB<NabhaDBSchema>('nabha-offline-db', 1, {
        upgrade(db) {
            // Create a store for typing sentences
            if (!db.objectStoreNames.contains('typing_sentences')) {
                db.createObjectStore('typing_sentences', { keyPath: 'id' });
            }
            
            // Create a store for quiz questions
            if (!db.objectStoreNames.contains('quiz_questions')) {
                db.createObjectStore('quiz_questions', { keyPath: 'id' });
            }
        },
    });
}

// Typing sentences operations
export async function saveTypingSentences(sentences: Array<any>) {
    if (!db) await initDB();
    const tx = db.transaction('typing_sentences', 'readwrite');
    for (const sentence of sentences) {
        await tx.store.put(sentence);
    }
    await tx.done;
}

export async function getRandomTypingSentence() {
    if (!db) await initDB();
    const allSentences = await db.getAll('typing_sentences');
    if (allSentences.length === 0) return null;
    return allSentences[Math.floor(Math.random() * allSentences.length)];
}

// Quiz questions operations
export async function saveQuizQuestions(questions: Array<any>) {
    if (!db) await initDB();
    const tx = db.transaction('quiz_questions', 'readwrite');
    for (const question of questions) {
        await tx.store.put(question);
    }
    await tx.done;
}

export async function getQuizQuestions(category?: string) {
    if (!db) await initDB();
    const allQuestions = await db.getAll('quiz_questions');
    if (category) {
        return allQuestions.filter(q => q.category === category);
    }
    return allQuestions;
}

export async function clearDatabase() {
    if (!db) await initDB();
    await Promise.all([
        db.clear('typing_sentences'),
        db.clear('quiz_questions')
    ]);
}