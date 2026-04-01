export interface SearchItem {
  id: string;
  feed_id: string;
  feed_title: string | null;
  permalink: string;
  title: string;
  description: string | null;
  published_date: Date | null;
  image: string | null;
  rank: number;
}

export interface SearchResponse {
  items: SearchItem[];
  next_cursor: string | null;
}
