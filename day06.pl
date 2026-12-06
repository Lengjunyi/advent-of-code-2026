use strict;
use warnings;

my %graph;
while (<STDIN>) {
    my ($u, @neighbors) = /\d+/g;
    next unless defined $u;
    $graph{$u} //= {};
    $graph{$u}{$_} = $graph{$_}{$u} = 1 for @neighbors;
}

my @queue = grep { keys %{$graph{$_}} < 4 } keys %graph;
my %seen = map { $_ => 1 } @queue;
for (my $i = 0; $i < @queue; ++$i) {
    for my $v (keys %{$graph{$queue[$i]}}) {
        push @queue, $v unless $seen{$v}++;
    }
}
print "$queue[-1]\n";
