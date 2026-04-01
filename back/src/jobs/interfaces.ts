export interface FeedRow {
  id: string;
  url: string;
}

export interface ItemUpsertedRow {
  id: string;
  image: string | null;
  image_source: string | null;
}
