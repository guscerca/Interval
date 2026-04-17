package Interval;

use strict 'vars';
use strict 'refs';

use Data::Dumper;

sub new {
	my ( $name, $start, $end ) = @_;

	my $temp;
	if ( $start > $end ) {
		$temp  = $start;
		$start = $end;
		$end   = $temp;
	}

	my $self = {
		name  => $name,
		start => $start,
		end   => $end
	};

	bless $self, Interval;
	return $self;
}

sub get_name {
	my $self = shift;

	return $self->{name};
}

sub contains {
	my $self = shift;

	my ($other_interval) = @_;

	return 1
	  if ( $other_interval->{start} >= $self->{start}
		&& $other_interval->{end} <= $self->{end} );

	return 0;
}

sub is_contained_by {
	my $self = shift;

	my ($other_interval) = @_;

	return 1
	  if ( $other_interval->{start} <= $self->{start}
		&& $other_interval->{end} >= $self->{end} );

	return 0;
}

sub to_str {
	my $self = shift;
	return
	    $self->{name}
	  . "\t Start:"
	  . $self->{start}
	  . "\tEnd:"
	  . $self->{end};
}

sub to_print {
	my $self = shift;
	print $self->to_str() . "\n";
}

sub get_start {
	my $self = shift;

	return $self->{start};
}

sub get_end {
	my $self = shift;

	return $self->{end};
}

sub set_start {
	my $self = shift;
	my ($start) = @_;
	$self->{start} = $start;
}

sub set_end {
	my $self = shift;
	my ($end) = @_;
	$self->{end} = $end;
}

sub get_length {
	my $self = shift;

	return ( $self->{end} - $self->{start} ) + 1;
}

sub overlap_length {
	my $self = shift;

	my ($other) = @_;

	my $other_start = $other->get_start();
	my $other_end   = $other->get_end();

	my $self_start = $self->get_start();
	my $self_end   = $self->get_end();

	# Return 0 if no overlap
	return 0 if $self_start > $other_end;
	return 0 if $self_end < $other_start;

	# Case
	# self        ||||||||
	# other       ||||||||
	# OR
	# self        ||||||||
	# other        |||||
	return $other->get_length() if $self->contains($other);

	# Case
	# self        ||||||||
	# other       ||||||||
	# OR
	# self        ||||||||
	# other      ||||||||||
	return $self->get_length() if $self->is_contained_by($other);

	# Case
	# self        ||||||||
	# other   |||||||

	return ( $other_end - $self_start + 1 )
	  if ( $self_start >= $other_start
		&& $self_start <= $other_end );

	# Case
	# self    ||||||||
	# other      |||||||

	return ( $self_end - $other_start + 1 )
	  if ( $other_start >= $self_start
		&& $other_start <= $self_end );

	die "Unexpected result on Interval::overlap_length() function!!!\n";
}

sub intersect {
	my $self = shift;

	my ($other) = @_;

	my $other_start = $other->get_start();
	my $other_end   = $other->get_end();

	my $self_start = $self->get_start();
	my $self_end   = $self->get_end();

	# Return 0 if no overlap
	return 0 if $self_start > $other_end;
	return 0 if $self_end < $other_start;

	my $intersection_name =
	  "intersection_" . $self->get_name() . "_" . $other->get_name();

	# Case
	# self        ||||||||
	# other       ||||||||
	# OR
	# self        ||||||||
	# other        |||||
	return Interval::new( $intersection_name,
		$other->get_start(), $other->get_end )
	  if $self->contains($other);

	# Case
	# self        ||||||||
	# other       ||||||||
	# OR
	# self        ||||||||
	# other      ||||||||||
	return Interval::new( $intersection_name,
		$self->get_start(), $self->get_end )
	  if $self->is_contained_by($other);

	# Case
	# self        ||||||||
	# other   |||||||

	return Interval::new( $intersection_name,
		$self->get_start(), $other->get_end() )
	  if ( $self_start >= $other_start
		&& $self_start <= $other_end );

	# Case
	# self    ||||||||
	# other      |||||||

	return Interval::new( $intersection_name,
		$other->get_start(), $self->get_end() )
	  if ( $other_start >= $self_start
		&& $other_start <= $self_end );

	die "Unexpected result on Interval::overlap_length() function!!!\n";
}

return 1;
