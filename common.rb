class PriorityQueue

  def initialize(lt=lambda {|a,b| a < b })
    @heap = [nil]
    @lt = lt
  end

  def length
    @heap.length-1
  end

  def push(element)
    @heap.push(element)
    bubble_up(@heap.length-1)
  end

  def pop
    @heap[1], @heap[-1] = @heap[-1], @heap[1]
    e = @heap.pop
    bubble_down(1)
    e
  end

  private

  def bubble_up(i)
    p = i/2
    if i > 1 && @lt.call(@heap[i], @heap[p])
      @heap[i], @heap[p] = @heap[p], @heap[i]
      bubble_up(p)
    end
  end

  def bubble_down(i)
    c = i*2
    if c < @heap.length
      c += 1 if c < @heap.length-1 && @lt.call(@heap[c+1], @heap[c])
      if @lt.call(@heap[c], @heap[i])
        @heap[i], @heap[c] = @heap[c], @heap[i]
        bubble_down(c)
      end
    end
  end

end

def shortest_path(start, at_goal, neighbors)
  # Dijkstra's algorithm.  Nodes must be able to serve as Hash keys
  # (i.e., must support hash and eql?).
  # at_goal(node) should return true if the node is the goal.
  # neighbors(node) should return [[node, distance], ...].
  # Returns a shortest path to the goal as a list of nodes or nil.
  distances = Hash.new {|h,k| h[k] = [Float::INFINITY, nil] }
  distances[start] = [0, nil]
  queue = PriorityQueue.new(lambda {|a,b| a[0] < b[0] })
  queue.push([0, start])
  while queue.length > 0
    dist, node = queue.pop
    if at_goal.call(node)
      path = []
      while !node.nil?
        path.push(node)
        node = distances[node][1]
      end
      return path.reverse
    end
    neighbors.call(node).each do |n,d|
      td = dist+d
      if td < distances[n][0]
        distances[n] = [td, node]
        queue.push([td, n])
      end
    end
  end
  nil
end
