import type { Feed } from './Feed'

export interface Source {
  description: string | null
  id: string
  title: string | null
  url: string | null
}

export interface SourceDetail extends Source {
  feeds: Feed[]
}
