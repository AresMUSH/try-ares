# An in-memory take on Ohm::Model by Claude AI. Same public API, but every model's data
# lives in plain Ruby hashes on its class instead of in Redis.

require "set"

class ObjectModel
  class Error < StandardError; end
  class MissingID < Error; end
  class IndexNotFound < Error; end
  class UniqueIndexViolation < Error; end

  MODELS = []

  # ------------------------------------------------------------------
  # Collections
  # ------------------------------------------------------------------

  # Read-only, lazily evaluated set of models (like Ohm::Set). It re-reads
  # the store every time you iterate it, so it always reflects current data.
  class Collection
    include Enumerable

    attr_reader :model

    def initialize(model, &source)
      @model  = model
      @source = source
    end

    def ids
      @model.synchronize { @source.call.select { |id| @model.exists?(id) } }
    end

    def each
      return to_enum(:each) unless block_given?

      ids.each do |id|
        record = @model[id]
        yield record if record
      end
    end

    def size
      ids.size
    end

    def empty?
      ids.empty?
    end

    def include?(record)
      record.kind_of?(@model) && !record.new? && ids.include?(record.id)
    end

    def exists?(id)
      ids.include?(id.to_s)
    end

    def [](id)
      @model[id] if exists?(id)
    end

    def fetch(list)
      list.map { |id| self[id] }
    end

    # Narrow the collection: elements that also match `dict`.
    def find(dict)
      keys = @model.filters(dict)
      Collection.new(@model) { ids & @model.ids_matching(keys) }
    end

    # Elements that do NOT match `dict`.
    def except(dict)
      keys = @model.filters(dict)
      Collection.new(@model) { ids - @model.ids_matching(keys) }
    end

    # Elements of this collection plus everything matching `dict`.
    def union(dict)
      keys = @model.filters(dict)
      Collection.new(@model) { ids | @model.ids_matching(keys) }
    end

    def inspect
      "#<#{self.class.name} #{@model.name} #{ids.inspect}>"
    end

    private

    def require_id(record)
      record.id or raise MissingID
    end
  end

  # Writable set of model references owned by another record (Ohm::MutableSet).
  class MutableSet < Collection
    def initialize(model, owner, owner_id, name)
      @owner, @owner_id, @name = owner, owner_id, name
      super(model) { backing.to_a }
    end

    def add(record)
      @model.synchronize { backing << require_id(record) }
      self
    end
    alias << add

    def delete(record)
      @model.synchronize { backing.delete(record.id) }
      self
    end

    def replace(records)
      @model.synchronize { backing.replace(records.map { |r| require_id(r) }) }
      self
    end

    private

    def backing
      @owner.members(@owner_id, @name) { Set.new }
    end
  end

  # Ordered list of model references, duplicates allowed (Ohm::List).
  class List < Collection
    def initialize(model, owner, owner_id, name)
      @owner, @owner_id, @name = owner, owner_id, name
      super(model) { backing.dup }
    end

    def push(record)
      @model.synchronize { backing.push(require_id(record)) }
      self
    end
    alias << push

    def unshift(record)
      @model.synchronize { backing.unshift(require_id(record)) }
      self
    end

    def pop
      id = @model.synchronize { backing.pop }
      id && @model[id]
    end

    def shift
      id = @model.synchronize { backing.shift }
      id && @model[id]
    end

    def last
      id = ids.last
      id && @model[id]
    end

    # Removes every occurrence, like Redis LREM 0.
    def delete(record)
      @model.synchronize { backing.delete(record.id) }
      self
    end

    def replace(records)
      @model.synchronize { backing.replace(records.map { |r| require_id(r) }) }
      self
    end

    private

    def backing
      @owner.members(@owner_id, @name) { [] }
    end
  end

  # ------------------------------------------------------------------
  # Storage (one store per model class, kept in a class instance variable)
  # ------------------------------------------------------------------

  def self.inherited(subclass)
    super
    MODELS << subclass
  end

  def self.store
    @store ||= {
      records:  {}, # id => { attribute => value }
      counters: {}, # id => { counter => Integer }
      tracked:  {}, # id => { set/list name => Set or Array of member ids }
      indices:  {}, # field => { value_string => Set[id, ...] }
      uniques:  {}, # field => { value_string => id }
      saved:    {}, # id => index/unique entries written by the last save
      last_id:  0
    }
  end

  # Wipe this model's data. `ObjectModel.flush` wipes every model.
  def self.flush
    synchronize do
      targets = equal?(ObjectModel) ? MODELS : [self]
      targets.each { |m| m.instance_variable_set(:@store, nil) }
    end
  end

  # JavaScript is single-threaded, so there's nothing to lock.
  def self.synchronize
    yield
  end

  # ------------------------------------------------------------------
  # Class API (mirrors Ohm::Model)
  # ------------------------------------------------------------------

  # Retrieve a record by ID.  User[1] / User["1"]
  def self.[](id)
    new(id: id).load! if id && exists?(id)
  end

  # ids.map(&User)
  def self.to_proc
    ->(id) { self[id] }
  end

  def self.exists?(id)
    store[:records].key?(id.to_s)
  end

  # Look up by a `unique` field.  User.with(:email, "foo@bar.com")
  def self.with(att, val)
    raise IndexNotFound, att.to_s unless uniques.include?(att)

    self[store[:uniques].dig(att, val.to_s)]
  end

  # Look up by `index`ed fields (AND-ed together).
  #   User.find(status: "pending", tag: ["ruby", "python"])
  def self.find(dict)
    keys = filters(dict)
    Collection.new(self) { ids_matching(keys) }
  end

  def self.fetch(ids)
    all.fetch(ids)
  end

  def self.index(attribute)
    indices << attribute unless indices.include?(attribute)
  end

  def self.unique(attribute)
    uniques << attribute unless uniques.include?(attribute)
  end

  #   set :posts, :Post
  def self.set(name, model)
    track(name)

    define_method(name) do
      MutableSet.new(self.class.resolve(model), self.class, id!, name)
    end
  end

  #   list :comments, :Comment
  def self.list(name, model)
    track(name)

    define_method(name) do
      List.new(self.class.resolve(model), self.class, id!, name)
    end
  end

  #   collection :posts, :Post   # => Post.find(user_id: id)
  def self.collection(name, model, reference = to_reference)
    define_method(name) do
      self.class.resolve(model).find(:"#{reference}_id" => id)
    end
  end

  #   reference :user, :User     # => user_id attribute + index + accessors
  def self.reference(name, model)
    reader = :"#{name}_id"
    writer = :"#{name}_id="

    attributes << reader unless attributes.include?(reader)

    index reader

    define_method(reader) do
      @attributes[reader]
    end

    define_method(writer) do |value|
      @_memo.delete(name)
      @attributes[reader] = value
    end

    define_method(:"#{name}=") do |value|
      @_memo.delete(name)
      send(writer, value ? value.id : nil)
    end

    define_method(name) do
      @_memo[name] ||= self.class.resolve(model)[send(reader)]
    end
  end

  #   attribute :name
  #   attribute :age, ->(x) { x.to_i }
  def self.attribute(name, cast = nil)
    attributes << name unless attributes.include?(name)

    if cast
      define_method(name) { cast[@attributes[name]] }
    else
      define_method(name) { @attributes[name] }
    end

    define_method(:"#{name}=") do |value|
      @attributes[name] = value
    end
  end

  #   counter :points
  def self.counter(name)
    counters << name unless counters.include?(name)

    define_method(name) do
      return 0 if new?

      model.store[:counters].dig(id, name) || 0
    end
  end

  def self.track(name)
    tracked << name unless tracked.include?(name)
  end

  def self.all
    Collection.new(self) { store[:records].keys }
  end

  def self.create(atts = {})
    new(atts).save
  end

  # ------------------------------------------------------------------
  # Instance API
  # ------------------------------------------------------------------

  def initialize(atts = {})
    reload_attributes(atts)
  end

  attr_reader :id

  def ==(other)
    other.kind_of?(model) && other.hash == hash
  end

  def hash
    new? ? super : [model, id].hash
  end
  alias eql? ==

  # Reload all attributes from the store.
  def load!
    reload_attributes(model.copy(model.store[:records].fetch(id, {}))) unless new?
    self
  end

  def reload_attributes(atts = {})
    @attributes = {}
    @_memo = {}
    update_attributes(atts)
  end

  # Read one attribute fresh from the store (ignoring local changes).
  def get(att)
    stored = model.store[:records].fetch(id!, {})
    @attributes[att] = model.copy_value(stored[att])
  end

  # Write one attribute straight to the store. Like Ohm, this skips
  # indices and uniques; use `update` for the safe version.
  def set(att, val)
    model.synchronize do
      if (record = model.store[:records][id!])
        if val.to_s.empty?
          record.delete(att)
        else
          record[att] = model.copy_value(val)
        end
      end
    end

    @attributes[att] = val
  end

  def new?
    !defined?(@id)
  end

  def exists?
    !new? && model.exists?(id)
  end

  def increment(att, count = 1)
    model.synchronize do
      counters = (model.store[:counters][id!] ||= Hash.new(0))
      counters[att.to_sym] += count
    end
  end

  def decrement(att, count = 1)
    increment(att, -count)
  end

  alias_method :incr, :increment
  alias_method :decr, :decrement

  def attributes
    @attributes
  end

  def to_hash
    attrs = {}
    attrs[:id] = id unless new?
    attrs
  end

  # Persist attributes and refresh indices/uniques. Counters and
  # sets/lists aren't touched. Raises UniqueIndexViolation on conflict,
  # in which case nothing is written.
  def save
    model.synchronize do
      indices = {}
      model.indices.each do |field|
        next unless (value = send(field))
        indices[field] = Array(value).map(&:to_s)
      end

      uniques = {}
      model.uniques.each do |field|
        next unless (value = send(field))
        uniques[field] = value.to_s
      end

      id = defined?(@id) ? @id : model.next_id
      model.write(id, sanitized_attributes, indices, uniques)
      @id = id
    end

    self
  end

  # Remove the record, its counters, its sets/lists, and its index entries.
  # Like Ohm, the instance keeps its id afterwards (new? stays false).
  def delete
    model.synchronize { model.erase(id!) }
    self
  end

  def update(attributes)
    update_attributes(attributes)
    save
  end

  def update_attributes(atts)
    atts.each { |att, val| send(:"#{att}=", val) }
  end

  # ------------------------------------------------------------------
  # Internals. Ohm's "protected" class methods are public in practice
  # (instances call them on their class), so these are too.
  # ------------------------------------------------------------------

  def self.to_reference
    name.to_s
      .match(/^(?:.*::)*(.*)$/)[1]
      .gsub(/([a-z\d])([A-Z])/, '\1_\2')
      .downcase.to_sym
  end

  def self.indices
    @indices ||= []
  end

  def self.uniques
    @uniques ||= []
  end

  def self.counters
    @counters ||= []
  end

  def self.tracked
    @tracked ||= []
  end

  def self.attributes
    @attributes ||= []
  end

  def self.resolve(model)
    model.kind_of?(Module) ? model : const_get(model)
  end

  def self.filters(dict)
    unless dict.kind_of?(Hash)
      raise ArgumentError,
        "You need to supply a hash with filters. " \
        "If you want to find by ID, use #{self}[id] instead."
    end

    dict.flat_map { |att, val| to_indices(att, val) }
  end

  def self.to_indices(att, val)
    raise IndexNotFound, att.to_s unless indices.include?(att)

    values = val.kind_of?(Enumerable) ? val.to_a : [val]
    values.map { |v| [att, v.to_s] }
  end

  # IDs (in creation order) that appear in every given index bucket.
  def self.ids_matching(keys)
    return [] if keys.empty?

    buckets = keys.map { |att, v| store[:indices].dig(att, v) || Set.new }
    store[:records].keys.select { |id| buckets.all? { |b| b.include?(id) } }
  end

  def self.members(owner_id, name, &default)
    (store[:tracked][owner_id] ||= {})[name] ||= default.call
  end

  def self.next_id
    loop do
      store[:last_id] += 1
      id = store[:last_id].to_s
      return id unless store[:records].key?(id)
    end
  end

  def self.write(id, attrs, indices, uniques)
    uniques.each do |field, value|
      owner = store[:uniques].dig(field, value)
      raise UniqueIndexViolation, "#{field} is not unique" if owner && owner != id
    end

    unindex(id)

    store[:records][id] = copy(attrs)

    indices.each do |field, values|
      values.each { |v| ((store[:indices][field] ||= {})[v] ||= Set.new) << id }
    end

    uniques.each { |field, value| (store[:uniques][field] ||= {})[value] = id }

    store[:saved][id] = { indices: indices, uniques: uniques }
  end

  def self.erase(id)
    unindex(id)
    store[:records].delete(id)
    store[:counters].delete(id)
    store[:tracked].delete(id)
  end

  def self.unindex(id)
    saved = store[:saved].delete(id) or return

    saved[:indices].each do |field, values|
      values.each do |v|
        bucket = store[:indices].dig(field, v) or next
        bucket.delete(id)
        store[:indices][field].delete(v) if bucket.empty?
      end
    end

    saved[:uniques].each do |field, value|
      store[:uniques][field].delete(value) if store[:uniques].dig(field, value) == id
    end
  end

  # Stored values are shallow copies, so changing an object you got back
  # doesn't change the stored data until you call `save`, as with a database.
  def self.copy(attrs)
    attrs.transform_values { |v| copy_value(v) }
  end

  def self.copy_value(value)
    value.frozen? ? value : value.dup
  end

  protected

  def id=(value)
    @id = value.to_s
  end

  def model
    self.class
  end

  def id!
    raise MissingID if new?
    @id
  end

  def sanitized_attributes
    model.attributes.each_with_object({}) do |field, result|
      val = send(field)
      result[field] = val unless val.nil?
    end
  end
end