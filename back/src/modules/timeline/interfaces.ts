export default interface TimelineItem {
  id: string;
  feed_id: string;
  source_title: string | null;
  feed_title: string | null;
  permalink: string;
  title: string;
  description: string | null;
  published_date: Date | null;
  updated_date: Date | null;
  image: string | null;
}

export interface TimelineResponse {
  items: TimelineItem[];
  next_cursor: string | null;
}
