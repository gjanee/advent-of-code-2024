# --- Day 23: LAN Party ---
#
# As The Historians wander around a secure area at Easter Bunny HQ,
# you come across posters for a LAN party scheduled for today!  Maybe
# you can find it; you connect to a nearby datalink port and download
# a map of the local network (your puzzle input).
#
# The network map provides a list of every connection between two
# computers.  For example:
#
# kh-tc
# qp-kh
# de-cg
# ka-co
# yn-aq
# qp-ub
# cg-tb
# vc-aq
# tb-ka
# wh-tc
# yn-cg
# kh-ub
# ta-co
# de-co
# tc-td
# tb-wq
# wh-td
# ta-ka
# td-qp
# aq-cg
# wq-ub
# ub-vc
# de-ta
# wq-aq
# wq-vc
# wh-yn
# ka-de
# kh-ta
# co-tc
# wh-qp
# tb-vc
# td-yn
#
# Each line of text in the network map represents a single connection;
# the line kh-tc represents a connection between the computer named kh
# and the computer named tc.  Connections aren't directional; tc-kh
# would mean exactly the same thing.
#
# LAN parties typically involve multiplayer games, so maybe you can
# locate it by finding groups of connected computers.  Start by
# looking for sets of three computers where each computer in the set
# is connected to the other two computers.
#
# In this example, there are 12 such sets of three inter-connected
# computers:
#
# aq,cg,yn
# aq,vc,wq
# co,de,ka
# co,de,ta
# co,ka,ta
# de,ka,ta
# kh,qp,ub
# qp,td,wh
# tb,vc,wq
# tc,td,wh
# td,wh,yn
# ub,vc,wq
#
# If the Chief Historian is here, and he's at the LAN party, it would
# be best to know that right away.  You're pretty sure his computer's
# name starts with t, so consider only sets of three computers where
# at least one computer's name starts with t.  That narrows the list
# down to 7 sets of three inter-connected computers:
#
# co,de,ta
# co,ka,ta
# de,ka,ta
# qp,td,wh
# tb,vc,wq
# tc,td,wh
# td,wh,yn
#
# Find all the sets of three inter-connected computers.  How many
# contain at least one computer with a name that starts with t?

Graph = Hash.new {|h,k| h[k] = Set.new }
open("23.in").each do |line|
  a, b = line.chomp.split("-")
  Graph[a].add(b)
  Graph[b].add(a)
end

triples = Set.new
Graph.each do |node,neighbors|
  neighbors.each do |n|
    (Graph[n] & neighbors).each do |nn|
      triples.add(Set.new([node, n, nn]))
    end
  end
end

puts triples.count {|t| t.any? {|n| n.start_with?("t") } }

# --- Part Two ---
#
# There are still way too many results to go through them all.  You'll
# have to find the LAN party another way and go there yourself.
#
# Since it doesn't seem like any employees are around, you figure they
# must all be at the LAN party.  If that's true, the LAN party will be
# the largest set of computers that are all connected to each other.
# That is, for each computer at the LAN party, that computer will have
# a connection to every other computer at the LAN party.
#
# In the above example, the largest set of computers that are all
# connected to each other is made up of co, de, ka, and ta.  Each
# computer in this set has a connection to every other computer in the
# set:
#
# ka-co
# ta-co
# de-co
# ta-ka
# de-ta
# ka-de
#
# The LAN party posters say that the password to get into the LAN
# party is the name of every computer at the LAN party, sorted
# alphabetically, then joined together with commas.  (The people
# running the LAN party are clearly a bunch of nerds.)  In this
# example, the password would be co,de,ka,ta.
#
# What is the password to get into the LAN party?
#
# --------------------
#
# This is the NP-complete maximum clique problem, in which we are to
# find the largest maximal clique.  Our approach is to try all
# possible ways of growing cliques with backtracking, which seems
# essentially the same as the Bron & Kerbosch algorithm.  The
# fundamental and essential optimization we employ is to avoid
# revisiting cliques already visited.

$seen = Set.new

def grow(clique, node)
  # Try adding `node` to `clique`.
  return if !clique.subset?(Graph[node])
  clique_plus = clique.clone.add(node)
  return if $seen.include?(clique_plus)
  $seen.add(clique_plus)
  Graph[node].each do |n|
    grow(clique_plus, n)
  end
end

Graph.keys.each do |node|
  grow(Set.new, node)
end

puts $seen.max_by {|c| c.length }.to_a.sort.join(",")
