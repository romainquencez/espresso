export default interface Source {
  id: string;
  url: string | null;
  title: string | null;
  description: string | null;
}

export interface SourceDetail extends Source {
  feeds: {
    id: string;
    url: string | null;
    title: string | null;
    description: string | null;
  }[];
}
