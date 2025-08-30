import { BravoNote, BravoFilter } from '../types/bravo';

export const filterNotes = (
  notes: BravoNote[],
  filter: BravoFilter,
  searchQuery: string
): BravoNote[] => {
  return notes.filter(note => {
    // 검색어 필터링
    if (searchQuery) {
      const searchLower = searchQuery.toLowerCase();
      const matchesSearch =
        note.content.toLowerCase().includes(searchLower) ||
        note.tags.some(tag => tag.toLowerCase().includes(searchLower));
      if (!matchesSearch) return false;
    }

    // 연도 필터링
    if (filter.year !== undefined) {
      const noteYear = new Date(note.createdAt).getFullYear();
      if (noteYear !== filter.year) return false;
    }

    // 월 필터링
    if (filter.month !== undefined) {
      const noteMonth = new Date(note.createdAt).getMonth() + 1;
      if (noteMonth !== filter.month) return false;
    }

    // 카테고리 필터링
    if (filter.category !== undefined && note.category !== filter.category) {
      return false;
    }

    // 폴더 필터링
    if (filter.folder !== undefined && note.folder !== filter.folder) {
      return false;
    }

    return true;
  });
};

export const sortNotes = (notes: BravoNote[]): BravoNote[] => {
  return [...notes].sort((a, b) => {
    // 최신순 정렬
    return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
  });
};

export const getAvailableYears = (notes: BravoNote[]): string[] => {
  const years = new Set(
    notes.map(note => new Date(note.createdAt).getFullYear().toString())
  );
  return Array.from(years).sort((a, b) => Number(b) - Number(a));
};

export const getAvailableMonths = (notes: BravoNote[], year: string): string[] => {
  const months = new Set(
    notes
      .filter(note => new Date(note.createdAt).getFullYear().toString() === year)
      .map(note => (new Date(note.createdAt).getMonth() + 1).toString())
  );
  return Array.from(months).sort((a, b) => Number(a) - Number(b));
}; 