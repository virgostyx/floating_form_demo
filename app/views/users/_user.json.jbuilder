json.extract! user, :id, :first_name, :last_name, :email, :phone, :birth_date, :country, :bio, :password_digest, :created_at, :updated_at
json.url user_url(user, format: :json)
