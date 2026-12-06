use strict;
use warnings;

my %graph;
while (<STDIN>) {
    my ($u, @neighbors) = /\d+/g;
    next unless defined $u;
    $graph{$u} //= {};
    $graph{$u}{$_} = $graph{$_}{$u} = 1 for @neighbors;
}

sub bfs {
    my ($start) = @_;
    my @queue = ($start);
    my %dist = ($start => 0);
    for (my $i = 0; $i < @queue; ++$i) {
        my $u = $queue[$i];
        for my $v (keys %{$graph{$u}}) {
            next if exists $dist{$v};
            $dist{$v} = $dist{$u} + 1;
            push @queue, $v;
        }
    }
    return \%dist;
}

my $side = int(sqrt scalar keys %graph) - 1;
my @corners = sort { $a <=> $b } grep { keys %{$graph{$_}} == 2 } keys %graph;
my $da = bfs($corners[0]);
my ($adjacent) = grep { $da->{$_} == $side } @corners;
my $db = bfs($adjacent);
my %pos = map {
    my $y = ($da->{$_} + $db->{$_} - $side) / 2;
    $_ => [$da->{$_} - $y, $y]
} keys %graph;
print((grep { $da->{$_} == $side && $db->{$_} == $side } keys %graph)[0], "\n");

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
