use strict;
use warnings;

my %graph;
while (<STDIN>) {
    my ($u, @neighbors) = /\d+/g;
    next unless defined $u;
    $graph{$u} //= {};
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
my $target = pop @anchors;
my @delta = ($anchors[2] - $anchors[0], $anchors[3] - $anchors[1]);
my @axes = abs($pos{2}[0] - $pos{1}[0]) == abs($delta[0]) ? (0, 1) : (1, 0);
my @answer = map {
    my $axis = $axes[$_];
    $anchors[$_] + ($pos{$target}[$axis] - $pos{1}[$axis])
        * ($delta[$_] * ($pos{2}[$axis] - $pos{1}[$axis]) <=> 0)
} (0, 1);
print join(',', @answer), "\n";
