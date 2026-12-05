import { Form, Head, router } from "@inertiajs/react"
import { Database, HardDrive, ShieldCheck, Trash2 } from "lucide-react"

import { Badge } from "@/components/ui/badge"
import { Button } from "@/components/ui/button"
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card"
import { Input } from "@/components/ui/input"
import { Label } from "@/components/ui/label"
import AppLayout from "@/layouts/app-layout"
import { dashboardPath } from "@/routes"
import type { BreadcrumbItem } from "@/types"

interface NoteItem {
  id: number
  title: string
  body: string | null
  author: string | null
  durable: boolean
  boot_id: string | null
  created_at: string | null
}

interface LiteBucketStatus {
  boot_id: string
  booted_at: string
  hostname: string
  ruby_version: string
  platform: string
  vfs_loaded: boolean
  integrity: string
  database_uri: string
  notes_count: number
  users_count: number
}

interface DashboardProps {
  notes: NoteItem[]
  status: LiteBucketStatus
}

const breadcrumbs: BreadcrumbItem[] = [
  {
    title: "Dashboard",
    href: dashboardPath(),
  },
]

export default function Dashboard({ notes, status }: DashboardProps) {
  return (
    <AppLayout breadcrumbs={breadcrumbs}>
      <Head title="Dashboard — LiteBucket Rails" />

      <div className="flex h-full flex-1 flex-col gap-4 overflow-x-auto rounded-xl p-4">
        <div className="grid auto-rows-min gap-4 md:grid-cols-3">
          <Card>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">
                LiteBucket SQLite VFS
              </CardTitle>
              <Database className="text-muted-foreground size-4" />
            </CardHeader>
            <CardContent>
              <div className="flex items-center gap-2 text-2xl font-bold">
                {status.vfs_loaded ? "Active" : "Local"}
                <Badge variant={status.vfs_loaded ? "default" : "secondary"}>
                  {status.integrity}
                </Badge>
              </div>
              <p className="text-muted-foreground mt-1 truncate font-mono text-xs">
                {status.database_uri}
              </p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">
                Ephemeral Container
              </CardTitle>
              <HardDrive className="text-muted-foreground size-4" />
            </CardHeader>
            <CardContent>
              <div className="font-mono text-2xl font-bold">
                {status.boot_id}
              </div>
              <p className="text-muted-foreground mt-1 text-xs">
                Ruby {status.ruby_version} ({status.platform})
              </p>
            </CardContent>
          </Card>

          <Card>
            <CardHeader className="flex flex-row items-center justify-between space-y-0 pb-2">
              <CardTitle className="text-sm font-medium">
                Durable Records (R2)
              </CardTitle>
              <ShieldCheck className="text-muted-foreground size-4" />
            </CardHeader>
            <CardContent>
              <div className="text-2xl font-bold">
                {status.notes_count} notes
              </div>
              <p className="text-muted-foreground mt-1 text-xs">
                {status.users_count} registered users
              </p>
            </CardContent>
          </Card>
        </div>

        <Card>
          <CardHeader>
            <CardTitle>Create Note (SQLite on Cloudflare R2)</CardTitle>
            <CardDescription>
              Every write commits through LiteBucket VFS to R2 and survives
              ephemeral redeploys and container hibernation.
            </CardDescription>
          </CardHeader>
          <CardContent>
            <Form
              action="/notes"
              method="post"
              resetOnSuccess
              className="flex flex-col gap-3 sm:flex-row sm:items-end"
            >
              {({ processing, errors }) => (
                <>
                  <div className="grid flex-1 gap-1.5">
                    <Label htmlFor="title">Title</Label>
                    <Input
                      id="title"
                      name="title"
                      required
                      placeholder="Survives Laravel Cloud redeploy..."
                    />
                    {errors.title && (
                      <p className="text-destructive text-xs">{errors.title}</p>
                    )}
                  </div>
                  <div className="grid flex-1 gap-1.5">
                    <Label htmlFor="body">Details (optional)</Label>
                    <Input
                      id="body"
                      name="body"
                      placeholder="Stored as LTX frames in R2"
                    />
                  </div>
                  <Button type="submit" disabled={processing}>
                    {processing ? "Saving..." : "Save Note"}
                  </Button>
                </>
              )}
            </Form>
          </CardContent>
        </Card>

        <Card className="flex-1">
          <CardHeader>
            <CardTitle>Persisted Notes</CardTitle>
            <CardDescription>
              Compare each note&apos;s boot ID against the current container (
              <span className="font-mono">{status.boot_id}</span>) after a
              redeploy or hibernation wake.
            </CardDescription>
          </CardHeader>
          <CardContent>
            {notes.length === 0 ? (
              <p className="text-muted-foreground text-sm">
                No notes yet. Create one above!
              </p>
            ) : (
              <div className="divide-y">
                {notes.map((note) => (
                  <div
                    key={note.id}
                    className="flex items-start justify-between gap-4 py-3"
                  >
                    <div className="min-w-0 flex-1">
                      <div className="flex flex-wrap items-center gap-2">
                        <span className="font-medium">{note.title}</span>
                        {note.boot_id && (
                          <Badge variant="outline" className="font-mono text-xs">
                            boot:{note.boot_id}
                          </Badge>
                        )}
                        {note.durable && (
                          <Badge variant="secondary" className="text-xs">
                            RPO=0
                          </Badge>
                        )}
                      </div>
                      {note.body && (
                        <p className="text-muted-foreground mt-1 text-sm">
                          {note.body}
                        </p>
                      )}
                    </div>
                    <Button
                      variant="ghost"
                      size="icon"
                      onClick={() => router.delete(`/notes/${note.id}`)}
                      aria-label="Delete note"
                    >
                      <Trash2 className="size-4" />
                    </Button>
                  </div>
                ))}
              </div>
            )}
          </CardContent>
        </Card>
      </div>
    </AppLayout>
  )
}
