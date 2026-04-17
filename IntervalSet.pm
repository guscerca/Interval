package IntervalSet;

use Interval;

use strict 'vars';
use strict 'refs';

use Data::Dumper;

my $debug = 0;

sub new {
	my ($name) = @_;

	my $self = { name => $name };

	bless $self, IntervalSet;
	return $self;
}

sub get_name {
	my $self = shift;

	return $self->{name};
}

sub read {
	my $self = shift;

	# id	start	end
	# id	12	38

	my ($filename) = @_;

	open IN, $filename or die "Unable to open file $filename";

	my @intervals;

	while (<IN>) {

		my $line = $_;

		print STDERR $line if $debug;

		chomp($line);
		my ( $id, $start, $end ) = split "\t", $line;

		if ( $start > $end ) {
			my $temp = $start;
			$start = $end;
			$end   = $temp;
		}

		print STDERR "Id: $id Start:$start End:$end\n" if $debug;
		my $temp_interval = Interval::new( $id, $start, $end );
		push( @intervals, $temp_interval );
		print STDERR "Temp interval start: " . $temp_interval->{start} . "\n"
		  if $debug;
		print STDERR "Interval start: " . $intervals[$#intervals]->{start} . "\n"
		  if $debug;

	}

	close(IN);

	#Sort segments
	@{ $self->{intervals} } = sort { $a->{start} <=> $b->{start} } @intervals;

	print STDERR ">>>>" . $self->{segs}[0]->{start} . "\n" if $debug;
	print STDERR ">>>>" . $intervals[0]->{start} . "\n" if $debug;
}

sub push {
	my $self = shift;
	my ($refInterval) = @_;

	push( @{ $self->{intervals} }, $refInterval );
	my @temp = @{ $self->{intervals} };
	@{ $self->{intervals} } = sort { $a->{start} <=> $b->{start} } @temp;
}

sub items_contained_by {
	my $self = shift;

	my ($other_interval) = @_;

	# Returns contained by other segment
	my @return_intervals;

	foreach my $curr_interval ( @{ $self->{intervals} } ) {
		next if $curr_interval->{end} < $other_interval->{start};
		last if $curr_interval->{start} > $other_interval->{end};

		push( @return_intervals, $curr_interval )
		  if $curr_interval->is_contained_by($other_interval);
	}

	return @return_intervals if scalar(@return_intervals) > 0;

	return 0;
}

sub contains {
	my $self = shift;

	my ($other_interval) = @_;

	# Returns intervals that contain other segment
	my @return_intervals;

	#Curr. interval: ----
	#Other interval: xxxx
		
	# next if:
	#      xxxxx
	# -----
	#     ^

	# last if:
	# xxxxx
	#  ----
	#  ^
	
		
	foreach my $curr_interval ( @{ $self->{intervals} } ) {
		next if $curr_interval->{end} < $other_interval->{start};
		last if $curr_interval->{start} > $other_interval->{start};

		push( @return_intervals, $curr_interval )
		  if $curr_interval->contains($other_interval);
	}

	return @return_intervals if scalar(@return_intervals) > 0;

	return 0;
}


sub overlaps{
	my $self = shift;

	my ($other_interval) = @_;
	
	my($intervals_ref, $interval_lengths_ref ) = $self->overlap_lengths( $other_interval );
	
	return scalar( @{$intervals_ref} );
}

sub overlaps_after_buffering{
	my $self = shift;

	my ($other_interval,$buffer) = @_;
	
	$other_interval->set_start( $other_interval->get_start() - $buffer );	
	$other_interval->set_end( $other_interval->get_end() + $buffer );
	
	my($intervals_ref, $interval_lengths_ref ) = $self->overlap_lengths( $other_interval );
	
	return scalar( @{$intervals_ref} );	
}

sub overlap_lengths {
	my $self = shift;

	my ($other_interval) = @_;

	# Returns intervals that overlaps the other interval
	my @return_intervals;
	
	# Length of overlap 
	my @interval_lengths;

	#Curr. interval: ----
	#Other interval: xxxx
		
	# next if:
	#      xxxxx
	# -----
	#     ^

	# last if:
	# xxxxx
	#      ----
	#      ^
	
	print "Overlap test:\n" if $debug;	
	foreach my $curr_interval ( @{ $self->{intervals} } ) {
		$curr_interval->to_print() if $debug;
		$other_interval->to_print() if $debug;
		
		next if $curr_interval->{end} < $other_interval->{start};
		last if $curr_interval->{start} > $other_interval->{end};

		my $length = $curr_interval->overlap_length($other_interval); 
		if( $length != 0 ){
			push( @return_intervals, $curr_interval );
			push( @interval_lengths, $length );		
		}  
		print "length: $length\n" if $debug;
	}

	return (\@return_intervals, \@interval_lengths);
}

sub get_arr{
	my $self = shift;
	return @{$self->{intervals}};
}

sub to_print {
	my $self = shift;

	foreach my $current_interval ( @{ $self->{intervals} } ) {
		$current_interval->to_print();
	}
}


return 1;
