class HardenConstraintsAndIndexes < ActiveRecord::Migration[8.0]
    def up
      change_column_default :users, :is_admin, from: nil, to: false
      change_column_default :rooms, :has_projector, from: nil, to: false
      change_column_default :rooms, :has_video_conference, from: nil, to: false
      execute "UPDATE users SET is_admin = 0 WHERE is_admin IS NULL"
      execute "UPDATE rooms SET has_projector = 0 WHERE has_projector IS NULL"
      execute "UPDATE rooms SET has_video_conference = 0 WHERE has_video_conference IS NULL"
      change_column_null :users, :name, false
      change_column_null :users, :email, false
      change_column_null :users, :is_admin, false
      change_column_null :rooms, :name, false
      change_column_null :rooms, :capacity, false
      change_column_null :reservations, :title, false
      change_column_null :reservations, :starts_at, false
      change_column_null :reservations, :ends_at, false
      add_index :users, :email, unique: true
      add_index :rooms, :capacity
      add_index :reservations, %i[room_id starts_at]
      add_index :reservations, %i[room_id ends_at]
      add_index :reservations, %i[user_id cancelled_at starts_at], name: "index_reservations_on_user_active_future"
    end
    def down
      remove_index :reservations, name: "index_reservations_on_user_active_future"
      remove_index :reservations, %i[room_id ends_at]
      remove_index :reservations, %i[room_id starts_at]
      remove_index :rooms, :capacity
      remove_index :users, :email
      change_column_null :reservations, :ends_at, true
      change_column_null :reservations, :starts_at, true
      change_column_null :reservations, :title, true
      change_column_null :rooms, :capacity, true
      change_column_null :rooms, :name, true
      change_column_null :users, :is_admin, true
      change_column_null :users, :email, true
      change_column_null :users, :name, true
      change_column_default :rooms, :has_video_conference, from: false, to: nil
      change_column_default :rooms, :has_projector, from: false, to: nil
      change_column_default :users, :is_admin, from: false, to: nil
    end
  end
  