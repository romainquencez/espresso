export interface TimelineEnclosure {
  credit: string
  description: string
  height: number | null
  link: string
  width: number | null
}

export interface TimelineItem {
  copyright: string
  description: string
  enclosures: TimelineEnclosure[]
  feed_id: string
  feed_title: string
  id: string
  permalink: string
  published_date: string
  title: string
  updated_date: string|null
}
