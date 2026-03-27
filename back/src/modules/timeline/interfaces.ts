interface Enclosure {
    width: number | null;
    link: string | null;
    height: number | null;
    description: string | null;
    credit: string | null;
}

export default interface TimelineItem {
    id: string;
    feed_id: string;
    feed_title: string | null;
    permalink: string;
    title: string;
    description: string | null;
    copyright: string | null;
    published_date: Date | null;
    updated_date: Date | null;
    enclosures: Enclosure[];
}
