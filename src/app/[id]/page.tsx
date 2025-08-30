"use client"

import { useBravo } from "@/context/BravoContext"
import { Button } from "@/components/ui/button"
import { useRouter } from "next/navigation"
import { useEffect, useState } from "react"
import { BravoNote } from "@/types/bravo"

export default function NoteDetail({ params }: { params: { id: string } }) {
  const router = useRouter()
  const { state, dispatch } = useBravo()
  const [note, setNote] = useState<BravoNote | null>(null)

  useEffect(() => {
    const foundNote = state.notes.find((n) => n.id === params.id)
    if (foundNote) {
      setNote(foundNote)
    } else {
      router.push("/")
    }
  }, [params.id, state.notes, router])

  const handleDelete = () => {
    if (window.confirm("정말로 이 노트를 삭제하시겠습니까?")) {
      dispatch({ type: "DELETE_NOTE", payload: params.id })
      router.push("/")
    }
  }

  if (!note) return null

  return (
    <main className="container mx-auto p-4">
      <div className="flex justify-between items-center mb-6">
        <h1 className="text-2xl font-bold">{note.title}</h1>
        <div className="space-x-2">
          <Button
            variant="outline"
            onClick={() => router.push(`/edit/${params.id}`)}
          >
            수정
          </Button>
          <Button variant="destructive" onClick={handleDelete}>
            삭제
          </Button>
        </div>
      </div>

      <div className="space-y-4">
        <div>
          <h2 className="text-lg font-semibold mb-2">카테고리</h2>
          <p>{note.category}</p>
        </div>

        <div>
          <h2 className="text-lg font-semibold mb-2">폴더</h2>
          <p>{note.folder}</p>
        </div>

        <div>
          <h2 className="text-lg font-semibold mb-2">내용</h2>
          <p className="whitespace-pre-wrap">{note.content}</p>
        </div>

        {note.tags.length > 0 && (
          <div>
            <h2 className="text-lg font-semibold mb-2">태그</h2>
            <div className="flex flex-wrap gap-2">
              {note.tags.map((tag) => (
                <span
                  key={tag}
                  className="px-2 py-1 bg-secondary text-secondary-foreground rounded-md text-sm"
                >
                  {tag}
                </span>
              ))}
            </div>
          </div>
        )}

        <div className="text-sm text-muted-foreground">
          <p>작성일: {new Date(note.createdAt).toLocaleString()}</p>
          <p>수정일: {new Date(note.updatedAt).toLocaleString()}</p>
        </div>
      </div>
    </main>
  )
} 