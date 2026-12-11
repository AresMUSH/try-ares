class User < ObjectModel
  attribute :email
  attribute :name
  index :name
  unique :email
  counter :points
  set :friends, :User

  def admin?
    self.name == 'Admin'
  end
end
  
# the output will go to your browser's console

user = User.create({ name: "Bob" })
user2 = User.create({ name: 'Admin'})

puts user.name
puts user.admin?

puts user2.name
puts user2.admin?

user3 = User.find({ name: "Bob" }).first
puts user3.name
puts user3 == user
