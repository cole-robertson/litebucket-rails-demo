# frozen_string_literal: true

module Api
  class NotesController < BaseController
    def index
      t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)
      notes = Note.recent.limit(100).map { |n| serialize_note(n) }
      read_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0).round(2)
      render json: {
        boot_id: LITEBUCKET_DEMO_BOOT_ID,
        count: Note.count,
        read_ms: read_ms,
        notes: notes
      }
    end

    def create
      durable = ActiveModel::Type::Boolean.new.cast(params[:durable]) == true
      t0 = Process.clock_gettime(Process::CLOCK_MONOTONIC)

      note = if durable && LiteBucket.loaded?
        LiteBucket.with_durable_commit do
          Note.create!(
            title: params.require(:title),
            body: params[:body],
            author: params[:author].presence || "api",
            durable: true,
            boot_id: LITEBUCKET_DEMO_BOOT_ID
          )
        end
      else
        Note.create!(
          title: params.require(:title),
          body: params[:body],
          author: params[:author].presence || "api",
          durable: durable,
          boot_id: LITEBUCKET_DEMO_BOOT_ID
        )
      end

      write_ms = ((Process.clock_gettime(Process::CLOCK_MONOTONIC) - t0) * 1000.0).round(2)
      render json: {
        note: serialize_note(note),
        write_ms: write_ms,
        boot_id: LITEBUCKET_DEMO_BOOT_ID
      }, status: :created
    end

    def destroy
      note = Note.find(params[:id])
      note.destroy!
      render json: {deleted_id: note.id, boot_id: LITEBUCKET_DEMO_BOOT_ID}
    end

    private

    def serialize_note(note)
      {
        id: note.id,
        title: note.title,
        body: note.body,
        author: note.author,
        durable: note.durable,
        boot_id: note.boot_id,
        created_at: note.created_at&.iso8601
      }
    end
  end
end
