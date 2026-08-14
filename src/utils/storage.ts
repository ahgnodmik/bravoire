import { BravoNote } from '../types/bravo';

const STORAGE_KEY = '@bravoire/notes';

export function saveNotes(notes: BravoNote[]) {
  if (typeof window !== 'undefined') {
    localStorage.setItem(STORAGE_KEY, JSON.stringify(notes));
  }
}

export function loadNotes(): BravoNote[] {
  if (typeof window !== 'undefined') {
    try {
      const data = localStorage.getItem(STORAGE_KEY);
      const parsed = data ? JSON.parse(data) : [];
      return Array.isArray(parsed) ? parsed : [];
    } catch (error) {
      console.error('Error loading notes:', error);
      return [];
    }
  }
  return [];
}

export const addNote = async (note: BravoNote) => {
  try {
    const notes = await loadNotes();
    notes.push(note);
    await saveNotes(notes);
  } catch (error) {
    console.error('Error adding note:', error);
    throw error;
  }
};

export const updateNote = async (updatedNote: BravoNote) => {
  try {
    const notes = await loadNotes();
    const index = notes.findIndex(note => note.id === updatedNote.id);
    if (index === -1) {
      throw new Error('Note not found');
    }
    notes[index] = updatedNote;
    await saveNotes(notes);
  } catch (error) {
    console.error('Error updating note:', error);
    throw error;
  }
};

export const deleteNote = async (id: string) => {
  try {
    const notes = await loadNotes();
    const filteredNotes = notes.filter(note => note.id !== id);
    await saveNotes(filteredNotes);
  } catch (error) {
    console.error('Error deleting note:', error);
    throw error;
  }
}; 