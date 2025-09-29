# --- Day 14: Restroom Redoubt ---
#
# One of The Historians needs to use the bathroom; fortunately, you
# know there's a bathroom near an unvisited location on their list,
# and so you're all quickly teleported directly to the lobby of Easter
# Bunny Headquarters.
#
# Unfortunately, EBHQ seems to have "improved" bathroom security again
# after your last visit.  The area outside the bathroom is swarming
# with robots!
#
# To get The Historian safely to the bathroom, you'll need a way to
# predict where the robots will be in the future.  Fortunately, they
# all seem to be moving on the tile floor in predictable straight
# lines.
#
# You make a list (your puzzle input) of all of the robots' current
# positions (p) and velocities (v), one robot per line.  For example:
#
# p=0,4 v=3,-3
# p=6,3 v=-1,-3
# p=10,3 v=-1,2
# p=2,0 v=2,-1
# p=0,0 v=1,3
# p=3,0 v=-2,-2
# p=7,6 v=-1,-3
# p=3,0 v=-1,-2
# p=9,3 v=2,3
# p=7,3 v=-1,2
# p=2,4 v=2,-3
# p=9,5 v=-3,-3
#
# Each robot's position is given as p=x,y where x represents the
# number of tiles the robot is from the left wall and y represents the
# number of tiles from the top wall (when viewed from above).  So, a
# position of p=0,0 means the robot is all the way in the top-left
# corner.
#
# Each robot's velocity is given as v=x,y where x and y are given in
# tiles per second.  Positive x means the robot is moving to the
# right, and positive y means the robot is moving down.  So, a
# velocity of v=1,-2 means that each second, the robot moves 1 tile to
# the right and 2 tiles up.
#
# The robots outside the actual bathroom are in a space which is 101
# tiles wide and 103 tiles tall (when viewed from above).  However, in
# this example, the robots are in a space which is only 11 tiles wide
# and 7 tiles tall.
#
# The robots are good at navigating over/under each other (due to a
# combination of springs, extendable legs, and quadcopters), so they
# can share the same tile and don't interact with each other.
# Visually, the number of robots on each tile in this example looks
# like this:
#
# 1.12.......
# ...........
# ...........
# ......11.11
# 1.1........
# .........1.
# .......1...
#
# These robots have a unique feature for maximum bathroom security:
# they can teleport.  When a robot would run into an edge of the space
# they're in, they instead teleport to the other side, effectively
# wrapping around the edges.  Here is what robot p=2,4 v=2,-3 does for
# the first few seconds:
#
# Initial state:
# ...........
# ...........
# ...........
# ...........
# ..1........
# ...........
# ...........
#
# After 1 second:
# ...........
# ....1......
# ...........
# ...........
# ...........
# ...........
# ...........
#
# After 2 seconds:
# ...........
# ...........
# ...........
# ...........
# ...........
# ......1....
# ...........
#
# After 3 seconds:
# ...........
# ...........
# ........1..
# ...........
# ...........
# ...........
# ...........
#
# After 4 seconds:
# ...........
# ...........
# ...........
# ...........
# ...........
# ...........
# ..........1
#
# After 5 seconds:
# ...........
# ...........
# ...........
# .1.........
# ...........
# ...........
# ...........
#
# The Historian can't wait much longer, so you don't have to simulate
# the robots for very long.  Where will the robots be after 100
# seconds?
#
# In the above example, the number of robots on each tile after 100
# seconds has elapsed looks like this:
#
# ......2..1.
# ...........
# 1..........
# .11........
# .....1.....
# ...12......
# .1....1....
#
# To determine the safest area, count the number of robots in each
# quadrant after 100 seconds.  Robots that are exactly in the middle
# (horizontally or vertically) don't count as being in any quadrant,
# so the only relevant robots are:
#
# ..... 2..1.
# ..... .....
# 1.... .....
#
# ..... .....
# ...12 .....
# .1... 1....
#
# In this example, the quadrants contain 1, 3, 4, and 1 robot.
# Multiplying these together gives a total safety factor of 12.
#
# Predict the motion of the robots in your list within a space which
# is 101 tiles wide and 103 tiles tall.  What will the safety factor
# be after exactly 100 seconds have elapsed?

R, C = 103, 101  # space dimensions

class Robot

  attr_reader :position

  def initialize(position, velocity)
    @position, @velocity = position, velocity
  end

  def move!(num_steps)
    p = @position + num_steps*@velocity
    @position = Complex.rect(p.real%R, p.imag%C)
  end

  def quadrant
    [@position.real <=> R/2, @position.imag <=> C/2]
  end

end

def load
  open("14.in").map {|line|
    pc, pr, vc, vr = line.scan(/-?\d+/).map(&:to_i)
    Robot.new(Complex.rect(pr, pc), Complex.rect(vr, vc))
  }
end

robots = load

robots.each do |r|
  r.move!(100)
end

puts [[-1, -1], [-1, 1], [1, -1], [1, 1]]
  .map {|q| robots.count {|r| r.quadrant == q } }
  .reduce(:*)

# --- Part Two ---
#
# During the bathroom break, someone notices that these robots seem
# awfully similar to ones built and used at the North Pole.  If
# they're the same type of robots, they should have a hard-coded
# Easter egg: very rarely, most of the robots should arrange
# themselves into a picture of a Christmas tree.
#
# What is the fewest number of seconds that must elapse for the robots
# to display the Easter egg?
#
# --------------------
#
# The first interesting puzzle of the year.  It's terribly
# underspecified.  Is the Christmas tree big or small?  A simple
# triangle or a more complex shape?  Filled or just an outline?
# Perfectly formed or does it have errors or artifacts?  Is it a
# variation on the calendar picture from the first year of Advent of
# Code (which would make sense, since this is an anniversary year)?
# As it turns out, it looks like this:
#
# *******************************
# *.............................*
# *.............................*
# *.............................*
# *.............................*
# *..............*..............*
# *.............***.............*
# *............*****............*
# *...........*******...........*
# *..........*********..........*
# *............*****............*
# *...........*******...........*
# *..........*********..........*
# *.........***********.........*
# *........*************........*
# *..........*********..........*
# *.........***********.........*
# *........*************........*
# *.......***************.......*
# *......*****************......*
# *........*************........*
# *.......***************.......*
# *......*****************......*
# *.....*******************.....*
# *....*********************....*
# *.............***.............*
# *.............***.............*
# *.............***.............*
# *.............................*
# *.............................*
# *.............................*
# *.............................*
# *******************************
#
# In the above, each asterisk represents one robot.  (While multiple
# robots can occupy the same tile, in the figure they are uniformly
# spread out... another underspecified aspect.)
#
# In past puzzles like this one, Eric took a compact figure and
# exploded it, with the result that the figure could be easily
# recovered by reversing the process and watching for when the
# bounding box size reached a minimum.  But in this puzzle there are
# always many robots scattered about.
#
# We offer two solutions.  The more robust solution assumes (only)
# that the figure is relatively small and solid and does not wrap
# around an edge.  We detect the figure's presence by looking for an
# increase in localized density.  Specifically, for each tile in the
# space we compute the sum of the number of robots in an 11x11
# neighborhood of the tile (equivalently, we convolve a 2D map of
# robot counts with an 11x11 box blur kernel) and watch for when the
# maximum of those exceeds a threshold of 80% filled.  There are 500
# robots total in our input, so a 80% threshold means that ~20% of
# all robots are in a small area.
#
# This is slow, though, even when using a linear time algorithm to
# compute the convolution (it doesn't help that Ruby's Matrix class is
# so slow).  The less robust solution below looks for the presence of
# a sequence of at least 8 robots adjacent in a row, which is
# sufficiently distinguishing.

robots = load

puts (1..).find {
  counts = R.times.map { [0]*C }
  robots.each do |r|
    r.move!(1)
    counts[r.position.real][r.position.imag] += 1
  end
  counts.any? {|row|
    longest_seq_len = row
      # Using `chunk` is slower than an explicit loop, but more
      # concise.
      .chunk {|c| c > 0 }
      .map {|nonzero,l| nonzero ? l.length : 0 }
      .max
    longest_seq_len > 7
  }
}

exit

# Here's the more robust solution:

require "matrix"

K = 11   # kernel dimension
T = 0.8  # threshold

class My_matrix < Matrix

  def [](i, j)
    if i.between?(0, row_count-1) && j.between?(0, column_count-1)
      super
    else
      0
    end
  end

  def convolve_boxcar_1d(size)
    # Convolve the matrix with a 1D (row-wise) boxcar function of
    # width `size`, which should be odd.  For a 2D convolution, invoke
    # this method, transpose, invoke this method again, transpose
    # again.
    kr = size/2  # kernel radius
    m = My_matrix.build(row_count, column_count) { 0 }
    (0...row_count).each do |r|
      m[r,0] = (0..kr).map {|c| self[r,c] }.sum
      (1...column_count).each do |c|
        m[r,c] = m[r,c-1] - self[r,c-kr-1] + self[r,c+kr]
      end
    end
    m
  end

end

robots = load

puts (1..).find {
  counts = My_matrix.build(R, C) { 0 }
  robots.each do |r|
    r.move!(1)
    counts[r.position.real,r.position.imag] += 1
  end
  m = counts.convolve_boxcar_1d(K).transpose.convolve_boxcar_1d(K).max
  m.to_f/(K*K) > T
}
