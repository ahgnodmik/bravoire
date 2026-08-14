"use client"

import { Card, CardContent, CardFooter, CardHeader, CardTitle } from "@/components/ui/card"
import { Badge } from "@/components/ui/badge"
import { format } from "date-fns"
import { Calendar, Folder, Tag } from "lucide-react"

interface NoteCardProps {
  note: {
    id: string
    title: string
    content: string
    category: string
    folder: string
    tags: string[]
    createdAt: Date
    updatedAt: Date
  }
  onClick?: () => void
}

export function NoteCard({ note, onClick }: NoteCardProps) {
  return (
    <Card className="cursor-pointer hover:shadow-md transition-shadow min-h-[60px] p-3" onClick={onClick}>
      <CardHeader className="p-0 mb-1">
        <CardTitle className="line-clamp-1 font-serif text-base md:text-lg">{note.title}</CardTitle>
      </CardHeader>
      <CardContent className="p-0 mb-1">
        <p className="text-sm text-muted-foreground line-clamp-2">{note.content}</p>
      </CardContent>
      <CardFooter className="flex flex-wrap gap-1 p-0">
        <Badge variant="secondary" className="flex items-center gap-1 text-xs">
          <Calendar className="h-3 w-3" />
          {format(note.createdAt, "MMM d, yyyy")}
        </Badge>
        <Badge variant="secondary" className="flex items-center gap-1 text-xs">
          <Folder className="h-3 w-3" />
          {note.folder}
        </Badge>
        {note.tags.map((tag) => (
          <Badge key={tag} variant="outline" className="flex items-center gap-1 text-xs">
            <Tag className="h-3 w-3" />
            {tag}
          </Badge>
        ))}
      </CardFooter>
    </Card>
  )
} 