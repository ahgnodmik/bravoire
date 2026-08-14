"use client"

import { useBravo } from "@/context/BravoContext"
import { Button } from "@/components/ui/button"
import { Input } from "@/components/ui/input"
import { Textarea } from "@/components/ui/textarea"
import { Label } from "@/components/ui/label"
import { Select } from "@/components/ui/select"
import { useRouter } from "next/navigation"
import { useState } from "react"
import { BravoNote, Category, Folder } from "@/types/bravo"

export default function CreateNote() {
  const router = useRouter()
  const { dispatch } = useBravo()
  const [title, setTitle] = useState("")
  const [content, setContent] = useState("")
  const [category, setCategory] = useState<Category>("일상")
  const [folder, setFolder] = useState<Folder>("기본")

  const handleSubmit = (e: React.FormEvent) => {
    e.preventDefault()

    const newNote: BravoNote = {
      id: Date.now().toString(),
      title,
      content,
      category,
      folder,
      images: [],
      tags: [],
      createdAt: new Date().toISOString(),
      updatedAt: new Date().toISOString(),
      isFavorite: false,
    }

    dispatch({ type: "ADD_NOTE", payload: newNote })
    router.push("/")
  }

  return (
    <main className="container mx-auto p-4">
      <h1 className="text-2xl font-bold mb-6">새 노트 작성</h1>

      <form onSubmit={handleSubmit} className="space-y-4">
        <div>
          <Label htmlFor="title">제목</Label>
          <Input
            id="title"
            value={title}
            onChange={(e) => setTitle(e.target.value)}
            required
          />
        </div>

        <div>
          <Label htmlFor="content">내용</Label>
          <Textarea
            id="content"
            value={content}
            onChange={(e) => setContent(e.target.value)}
            required
          />
        </div>

        <div>
          <Label htmlFor="category">카테고리</Label>
          <Select
            value={category}
            onValueChange={(value) => setCategory(value as Category)}
          >
            <option value="일상">일상</option>
            <option value="여행">여행</option>
            <option value="음식">음식</option>
            <option value="취미">취미</option>
            <option value="기타">기타</option>
          </Select>
        </div>

        <div>
          <Label htmlFor="folder">폴더</Label>
          <Select
            value={folder}
            onValueChange={(value) => setFolder(value as Folder)}
          >
            <option value="기본">기본</option>
            <option value="중요">중요</option>
            <option value="보관">보관</option>
          </Select>
        </div>

        <div className="flex justify-end space-x-2">
          <Button type="button" variant="outline" onClick={() => router.back()}>
            취소
          </Button>
          <Button type="submit">저장</Button>
        </div>
      </form>
    </main>
  )
} 