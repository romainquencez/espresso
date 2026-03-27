interface Enclosure {
  width: number | null;
  link: string | null;
  height: number | null;
  description: string | null;
  credit: string | null;
}

export interface SearchItem {
  id: string;
  feed_id: string;
  feed_title: string | null;
  permalink: string;
  title: string;
  description: string | null;
  published_date: Date | null;
  enclosures: Enclosure[];
  rank: number;
}

export interface SearchResponse {
  items: SearchItem[];
  next_cursor: string | null;
}
