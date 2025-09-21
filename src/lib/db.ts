import Dexie, { type Table } from 'dexie';

// Define the structure of a Module object that we'll store
export interface Module {
	id: number;
	created_at: string;
	title: string;
	subject: string;
	size_mb: number;
}

// This is our Dexie database class
export class MySubClassedDexie extends Dexie {
	// 'modules' is a table in our database.
	// The 'Table<Module, number>' part tells Dexie:
	// - The data in this table will look like our 'Module' interface.
	// - The primary key of the table is a 'number' (the module's id).
	modules!: Table<Module, number>;

	constructor() {
		super('nabhaLearnDatabase'); // The name of our local database
		this.version(1).stores({
			// Here we define the schema for our tables.
			// '++id' means 'id' is the primary key and it's auto-incrementing.
			// We list other fields we might want to search by later.
			modules: '++id, title, subject'
		});
	}
}

// Create a single, reusable instance of our database
export const db = new MySubClassedDexie();
