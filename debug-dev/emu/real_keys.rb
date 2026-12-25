# Keys as the engine has them: trigger only in the frame a key goes down,
# repeat then too and again after 23 frames, press for as long as it's held.
class << Input
  alias monkey_update update
  def update
    @held ||= {}
    now = $HELD || []
    @held.keys.each { |k| @held.delete(k) unless now.include?(k) }
    now.each { |k| @held[k] = (@held[k] || -1) + 1 }
    monkey_update
  end
  def trigger?(k); (@held ||= {})[k] == 0; end
  def press?(k);   !(@held ||= {})[k].nil?; end
  def repeat?(k);  n = (@held ||= {})[k]; !n.nil? && (n == 0 || (n >= 23 && (n - 23) % 6 == 0)); end
end
