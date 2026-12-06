use strict;
use warnings;

my %graph;
while (<STDIN>) {
    my ($u, @neighbors) = /\d+/g;
    next unless defined $u;
    $graph{$u}{$_} = $graph{$_}{$u} = 1 for @neighbors;
}

my $side = int(sqrt scalar keys %graph) - 1;
my ($corner) = grep { keys %{$graph{$_}} == 2 } keys %graph;
my @grid = ([$corner]);
my %pos = ($corner => [0, 0]);
for my $d (1 .. 2 * $side) {
    for my $x (1 .. $d - 1, 0, $d) {
        my $y = $d - $x;
        next if $x > $side || $y > $side;
        my @parents = ($x ? $grid[$x - 1][$y] : (), $y ? $grid[$x][$y - 1] : ());
        my ($u) = grep {
            !exists $pos{$_} && (@parents == 1 || exists $graph{$parents[1]}{$_})
        } keys %{$graph{$parents[0]}};
        $grid[$x][$y] = $u;
        $pos{$u} = [$x, $y];
    }
}
print $grid[$side / 2][$side / 2], "\n";

my @anchors = @ARGV ? @ARGV : (47, 30, 29, 59, 56, 35, 2026);
my @delta = map { $anchors[$_ + 2] - $anchors[$_] } (0, 1);
print join(',', map {
    my $axis = abs($pos{2}[0] - $pos{1}[0]) == abs($delta[$_]) ? 0 : 1;
    $anchors[$_] + ($pos{$anchors[-1]}[$axis] - $pos{1}[$axis])
        * $delta[$_] / ($pos{2}[$axis] - $pos{1}[$axis])
} (0, 1)), "\n";
