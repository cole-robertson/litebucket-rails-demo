# frozen_string_literal: true

class NotesController < InertiaController
  def create
    durable = ActiveModel::Type::Boolean.new.cast(params[:durable]) == true
    attrs = {
      title: params[:title],
      body: params[:body],
      author: Current.user&.name || "anonymous",
      durable: durable,
      boot_id: LITEBUCKET_DEMO_BOOT_ID
    }

    note = if durable && LiteBucket.loaded?
      LiteBucket.with_durable_commit { Note.create(attrs) }
    else
      Note.create(attrs)
    end

    if note.persisted?
      redirect_to dashboard_path, notice: "Note saved to LiteBucket SQLite on R2"
    else
      redirect_to dashboard_path, inertia: {errors: note.errors}
    end
  end

  def destroy
    Note.find(params[:id]).destroy!
    redirect_to dashboard_path, notice: "Note deleted"
  end
end
