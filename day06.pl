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
for my $swap (0, 1) {
    for my $sx (-1, 1) {
        for my $sy (-1, 1) {
            my $transform = sub {
                my ($x, $y) = @{$pos{$_[0]}};
                ($x, $y) = ($y, $x) if $swap;
                return ($sx * $x, $sy * $y);
            };
            my @origin = $transform->(1);
            my ($ox, $oy) = ($anchors[0] - $origin[0], $anchors[1] - $origin[1]);
            next if grep {
                my ($x, $y) = $transform->($_);
                $x + $ox != $anchors[2 * ($_ - 1)] || $y + $oy != $anchors[2 * ($_ - 1) + 1]
            } (2, 3);
            my ($x, $y) = $transform->($target);
            print $x + $ox, ",", $y + $oy, "\n";
            exit;
        }
    }
}
die "No orientation matches the anchor coordinates\n";
