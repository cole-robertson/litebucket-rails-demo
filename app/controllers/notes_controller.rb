# frozen_string_literal: true

class NotesController < InertiaController
  rate_limit to: 30,
    within: 1.minute,
    only: %i[create destroy],
    with: -> { redirect_to dashboard_path, alert: "Rate limit exceeded. Try again in a moment." }

  def create
    max_notes = ENV.fetch("DEMO_MAX_NOTES", "100").to_i
    if Note.count >= max_notes
      return redirect_to dashboard_path, alert: "Demo limit reached (#{max_notes} notes max in this ephemeral sandbox)."
    end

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
