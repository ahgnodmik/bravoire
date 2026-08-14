"use client"

import React, { createContext, useContext, useReducer, useEffect, useRef } from 'react';
import { BravoNote, BravoFilter, Category, Folder } from '@/types/bravo';
import { loadNotes, saveNotes } from '../utils/storage';
import { filterNotes, sortNotes } from '../utils/filterUtils';

interface BravoState {
  notes: BravoNote[];
  filters: BravoFilter;
  searchQuery: string;
  isLoading: boolean;
  error: string | null;
}

type BravoAction =
  | { type: 'SET_NOTES'; payload: BravoNote[] }
  | { type: 'ADD_NOTE'; payload: BravoNote }
  | { type: 'UPDATE_NOTE'; payload: BravoNote }
  | { type: 'DELETE_NOTE'; payload: string }
  | { type: 'SET_FILTERS'; payload: BravoFilter }
  | { type: 'SET_SEARCH_QUERY'; payload: string }
  | { type: 'SET_LOADING'; payload: boolean }
  | { type: 'SET_ERROR'; payload: string | null };

const initialState: BravoState = {
  notes: [],
  filters: {},
  searchQuery: '',
  isLoading: false,
  error: null,
};

const BravoContext = createContext<{
  state: BravoState;
  dispatch: React.Dispatch<BravoAction>;
} | undefined>(undefined);

const bravoReducer = (state: BravoState, action: BravoAction): BravoState => {
  switch (action.type) {
    case 'SET_NOTES':
      return {
        ...state,
        notes: action.payload,
        isLoading: false,
        error: null,
      };

    case 'ADD_NOTE':
      return {
        ...state,
        notes: [...state.notes, action.payload],
      };

    case 'UPDATE_NOTE':
      return {
        ...state,
        notes: state.notes.map((note) =>
          note.id === action.payload.id ? action.payload : note
        ),
      };

    case 'DELETE_NOTE':
      return {
        ...state,
        notes: state.notes.filter((note) => note.id !== action.payload),
      };

    case 'SET_FILTERS':
      return {
        ...state,
        filters: action.payload,
      };

    case 'SET_SEARCH_QUERY':
      return {
        ...state,
        searchQuery: action.payload,
      };

    case 'SET_LOADING':
      return {
        ...state,
        isLoading: action.payload,
      };

    case 'SET_ERROR':
      return {
        ...state,
        error: action.payload,
        isLoading: false,
      };

    default:
      return state;
  }
};

export function BravoProvider({ children }: { children: React.ReactNode }) {
  const [state, dispatch] = useReducer(bravoReducer, initialState);
  const hasLoaded = useRef(false);

  useEffect(() => {
    const loadInitialData = async () => {
      try {
        dispatch({ type: 'SET_LOADING', payload: true });
        const notes = await loadNotes();
        dispatch({ type: 'SET_NOTES', payload: notes });
        hasLoaded.current = true;
      } catch (error) {
        dispatch({
          type: 'SET_ERROR',
          payload: 'Failed to load notes',
        });
      }
    };

    loadInitialData();
  }, []);

  useEffect(() => {
    const saveData = async () => {
      try {
        await saveNotes(state.notes);
      } catch (error) {
        dispatch({
          type: 'SET_ERROR',
          payload: 'Failed to save notes',
        });
      }
    };

    // 초기 로드 완료 전 저장 금지 — 빈 초기 상태가 기존 데이터를 덮어쓰는 것 방지.
    // 로드 후에는 빈 배열도 저장해야 마지막 노트 삭제가 유지됨.
    if (hasLoaded.current) {
      saveData();
    }
  }, [state.notes]);

  return (
    <BravoContext.Provider value={{ state, dispatch }}>
      {children}
    </BravoContext.Provider>
  );
}

export function useBravo() {
  const context = useContext(BravoContext);
  if (context === undefined) {
    throw new Error('useBravo must be used within a BravoProvider');
  }
  return context;
} 