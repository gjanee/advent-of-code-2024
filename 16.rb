# --- Day 16: Reindeer Maze ---
#
# It's time again for the Reindeer Olympics!  This year, the big event
# is the Reindeer Maze, where the Reindeer compete for the lowest
# score.
#
# You and The Historians arrive to search for the Chief right as the
# event is about to start.  It wouldn't hurt to watch a little, right?
#
# The Reindeer start on the Start Tile (marked S) facing East and need
# to reach the End Tile (marked E).  They can move forward one tile at
# a time (increasing their score by 1 point), but never into a wall
# (#).  They can also rotate clockwise or counterclockwise 90 degrees
# at a time (increasing their score by 1000 points).
#
# To figure out the best place to sit, you start by grabbing a map
# (your puzzle input) from a nearby kiosk.  For example:
#
# ###############
# #.......#....E#
# #.#.###.#.###.#
# #.....#.#...#.#
# #.###.#####.#.#
# #.#.#.......#.#
# #.#.#####.###.#
# #...........#.#
# ###.#.#####.#.#
# #...#.....#.#.#
# #.#.#.###.#.#.#
# #.....#...#.#.#
# #.###.#.#.#.#.#
# #S..#.....#...#
# ###############
#
# There are many paths through this maze, but taking any of the best
# paths would incur a score of only 7036.  This can be achieved by
# taking a total of 36 steps forward and turning 90 degrees a total of
# 7 times:
#
# ###############
# #.......#....E#
# #.#.###.#.###^#
# #.....#.#...#^#
# #.###.#####.#^#
# #.#.#.......#^#
# #.#.#####.###^#
# #..>>>>>>>>v#^#
# ###^#.#####v#^#
# #>>^#.....#v#^#
# #^#.#.###.#v#^#
# #^....#...#v#^#
# #^###.#.#.#v#^#
# #S..#.....#>>^#
# ###############
#
# Here's a second example:
#
# #################
# #...#...#...#..E#
# #.#.#.#.#.#.#.#.#
# #.#.#.#...#...#.#
# #.#.#.#.###.#.#.#
# #...#.#.#.....#.#
# #.#.#.#.#.#####.#
# #.#...#.#.#.....#
# #.#.#####.#.###.#
# #.#.#.......#...#
# #.#.###.#####.###
# #.#.#...#.....#.#
# #.#.#.#####.###.#
# #.#.#.........#.#
# #.#.#.#########.#
# #S#.............#
# #################
#
# In this maze, the best paths cost 11048 points; following one such
# path would look like this:
#
# #################
# #...#...#...#..E#
# #.#.#.#.#.#.#.#^#
# #.#.#.#...#...#^#
# #.#.#.#.###.#.#^#
# #>>v#.#.#.....#^#
# #^#v#.#.#.#####^#
# #^#v..#.#.#>>>>^#
# #^#v#####.#^###.#
# #^#v#..>>>>^#...#
# #^#v###^#####.###
# #^#v#>>^#.....#.#
# #^#v#^#####.###.#
# #^#v#^........#.#
# #^#v#^#########.#
# #S#>>^..........#
# #################
#
# Note that the path shown above includes one 90 degree turn as the
# very first move, rotating the Reindeer from facing East to facing
# North.
#
# Analyze your map carefully.  What is the lowest score a Reindeer
# could possibly get?
#
# --------------------
#
# A shortest path problem with a twist.  Nodes in the movement graph
# comprise a grid position and travel direction.  Note that there may
# be multiple nodes at the end tile corresponding to different paths
# to that tile; these are treated as equivalent.

require_relative "common"

r0, c0 = nil, nil
Grid = open("16.in").each_with_index.map {|line,r|
  if line.include?("S")
    r0, c0 = r, line.index("S")
  end
  line.chomp
}

Directions = [[0, 1], [1, 0], [0, -1], [-1, 0]]  # in right turn order

class Node

  attr_reader :r, :c, :d

  def initialize(r, c, d)
    # row, column, direction index
    @r, @c, @d = r, c, d
  end

  def hash
    [@r, @c, @d].hash
  end

  def eql?(other)
    [@r, @c, @d] == [other.r, other.c, other.d]
  end

  def at_goal?
    Grid[@r][@c] == "E"
  end

  def neighbors
    # return [[node, cost], ...]
    l = []
    [-1, 0, 1].each do |turn|
      nd = (@d+turn)%4
      dr, dc = Directions[nd]
      nr, nc = @r+dr, @c+dc
      if Grid[nr][nc] != "#"
        l.push([Node.new(nr, nc, nd), turn == 0 ? 1 : 1001])
      end
    end
    l
  end

end

# Variation on Dijkstra's algorithm to support part 2.  We record
# every previous node to a node that is part of a shortest path, and
# we don't terminate the algorithm until we've visited every path to
# every node at the end tile.  Don't be mistaken in thinking that this
# approach yields all shortest paths, however.  Consider the shortest
# paths from A to G in the following graph, in which every edge has
# the same weight and the edges flow from left to right:
#
#   B   E
#  / \ / \
# A   D   G
#  \ / \ /
#   C   F
#
# Our algorithm will record that G has previous nodes E and F, and D
# has previous nodes B and C, but it will not produce the
# combinatorial possibilities of shortest paths.  This feels a little
# unsatisfying, but for part 2 it will be sufficient.
#
# In the following:
#
# distances: {node => [best known distance, [previous node, ...]]}
# queue: [[distance, node], ...]

distances = Hash.new {|h,k| h[k] = [Float::INFINITY, []] }
start = Node.new(r0, c0, 0)
distances[start] = [0, []]
queue = PriorityQueue.new(lambda {|a,b| a[0] < b[0] })
queue.push([0, start])
goal_dist = nil
while queue.length > 0
  dist, node = queue.pop
  break if !goal_dist.nil? && dist > goal_dist
  if node.at_goal?
    goal_dist = dist
  end
  node.neighbors.each do |n,d|
    td = dist+d
    if td <= distances[n][0]
      if td < distances[n][0]
        distances[n] = [td, [node]]
      else
        distances[n][1].push(node)
      end
      queue.push([td, n])
    end
  end
end

puts distances.find {|node,_| node.at_goal? }[1][0]

# --- Part Two ---
#
# Now that you know what the best paths look like, you can figure out
# the best spot to sit.
#
# Every non-wall tile (S, ., or E) is equipped with places to sit
# along the edges of the tile.  While determining which of these tiles
# would be the best spot to sit depends on a whole bunch of factors
# (how comfortable the seats are, how far away the bathrooms are,
# whether there's a pillar blocking your view, etc.), the most
# important factor is whether the tile is on one of the best paths
# through the maze.  If you sit somewhere else, you'd miss all the
# action!
#
# So, you'll need to determine which tiles are part of any best path
# through the maze, including the S and E tiles.
#
# In the first example, there are 45 tiles (marked O) that are part of
# at least one of the various best paths through the maze:
#
# ###############
# #.......#....O#
# #.#.###.#.###O#
# #.....#.#...#O#
# #.###.#####.#O#
# #.#.#.......#O#
# #.#.#####.###O#
# #..OOOOOOOOO#O#
# ###O#O#####O#O#
# #OOO#O....#O#O#
# #O#O#O###.#O#O#
# #OOOOO#...#O#O#
# #O###.#.#.#O#O#
# #O..#.....#OOO#
# ###############
#
# In the second example, there are 64 tiles that are part of at least
# one of the best paths:
#
# #################
# #...#...#...#..O#
# #.#.#.#.#.#.#.#O#
# #.#.#.#...#...#O#
# #.#.#.#.###.#.#O#
# #OOO#.#.#.....#O#
# #O#O#.#.#.#####O#
# #O#O..#.#.#OOOOO#
# #O#O#####.#O###O#
# #O#O#..OOOOO#OOO#
# #O#O###O#####O###
# #O#O#OOO#..OOO#.#
# #O#O#O#####O###.#
# #O#O#OOOOOOO..#.#
# #O#O#O#########.#
# #O#OOO..........#
# #################
#
# Analyze your map further.  How many tiles are part of at least one
# of the best paths through the maze?

seen = Set.new

def backtrack(node, distances, seen)
  seen.add(node)
  distances[node][1].each do |n|
    backtrack(n, distances, seen) if !seen.include?(n)
  end
end

distances.keys.filter(&:at_goal?).each do |n|
  backtrack(n, distances, seen)
end

puts seen.map {|n| [n.r, n.c] }.uniq.length
