package IntervalUtils;

use IntervalSet;
use Interval;

use strict 'vars';
use strict 'refs';

use Data::Dumper;

my $debug = 1;

# Try to stack intervals in the minimum number of layers as possible
# Example:

# Input:
# -----
#        -----
#               ---
# -----------
#             ------

# Output:
# -----   -----  ---
# ----------- ------

sub stack {
	my ( $interval_set, $buffer ) = @_;
	
	$buffer = 0 if not defined $buffer;

	my @sorted_interval_arr = sort_by_length($interval_set);

	# Arrays of IntervalSets,
	# first dimension indicates the layers
	my @stack;

	while ( my $curr_interval = shift @sorted_interval_arr ) {

		my $not_added_yet = 1;

		# Trying to add to current layers
		my $cont_layer = 1;
		foreach my $curr_layer (@stack) {
			if (
				not $curr_layer->overlaps_after_buffering(
					$curr_interval, $buffer
				)
			  )
			{
				$curr_layer->push($curr_interval);
				$not_added_yet = 0;

				if ($debug) {
					print "Adding:\n";
					$curr_interval->to_print();
					print "to layer :" . ($cont_layer) . "\n\n";
				}

				last;
			}
			$cont_layer++;
		}

		# Not able to add to any of the current layers
		# then creating a new layer and adding to it.
		if ($not_added_yet) {
			push( @stack, IntervalSet::new() );

			if ($debug) {
				print "Adding:\n";
				$curr_interval->to_print();
				print "to layer :" . ( $#stack + 1 ) . "\n\n";
			}
			$stack[$#stack]->push($curr_interval);
		}

	}

	my @rev_stack = reverse @stack;

	#@stack = @rev_stack;

	return @stack;
}

# Collapse intervals
# Example:

# Input:
# -----
#        ---
#               ---
# ---------
#             ------

# Output:
# ----------  ------

sub collapse {
	my ( $interval_set, $buffer ) = @_;

	my $collapsed = IntervalSet::new();

	$buffer = 0 if not defined $buffer;

	my @coords;
	foreach  my $curr_interval ( $interval_set->get_arr() ) {
		push @coords,
		  { type => "start", coord => $curr_interval->get_start() - $buffer };
		push @coords,
		  { type => "end", coord => $curr_interval->get_end() + $buffer };
	}

	my @sorted =
	  sort { $a->{coord} <=> $b->{coord} } @coords;

	my $union_start      = -1;
	my $collapsed_intervals = 0;
	
	my $region = 1;

	foreach my $item (@sorted) {
		my $type  = $item->{type};
		my $coord = $item->{coord};

		if ( $type eq "start" ) {

			$union_start = $coord if ( $collapsed_intervals == 0 );
			$collapsed_intervals++;
		}
		else {

			$collapsed_intervals--;
			if ( $collapsed_intervals == 0 ) {
				my $union_end = $coord;
				$collapsed->push( Interval::new("region_$region",$union_start,$union_end) );				
				$region++;
				$union_start =  -1;
			}

		}
	}

	return $collapsed;
}



# Union intervals
# Example:

# Input 1:
# -----
#        ---
#               ---

# Input 2:
# -------
#             ---

# Output:
# ----------  -----

sub add {
	my ( $interval_set_1, $interval_set_2  ) = @_;

	my $combined = IntervalSet::new();

	foreach  my $curr_interval ( $interval_set_1->get_arr() ) {
		$combined->push( $curr_interval );
	}

	foreach  my $curr_interval ( $interval_set_2->get_arr() ) {
		$combined->push( $curr_interval );
	}
	
	return $combined;
}


sub union {
	my ( $interval_set_1, $interval_set_2  ) = @_;

	my $combined = add( $interval_set_1, $interval_set_2 );
	
	my $union = collapse( $combined, 0 );
	
	return $union;
}


# Split IntervalSet in hash of IntervalSets based on id/name of intervals. 
# The key of the hash is the id of all the intervals it contains.
sub split_by_id {
	my ( $interval_set ) = @_;

	my %split;
	foreach  my $curr_interval ( $interval_set->get_arr() ) {		
		my $curr_interval_name = $curr_interval->get_name();		
		if( not defined( $split{ $curr_interval_name } ) ){
			$split{ $curr_interval_name } = IntervalSet::new();
			$split{ $curr_interval_name }->push( $curr_interval );
		}else{
			$split{ $curr_interval_name }->push( $curr_interval );			
		}		
	}
		
	return %split;
}

sub print_stack {
	my @stack      = @_;
	my $cont_layer = 1;
	foreach my $cur_layer (@stack) {
		print "Layer $cont_layer:\n";
		$cur_layer->to_print();
		print "\n\n";
		$cont_layer++;
	}
}

sub sort_by_length {
	my ($interval_set) = @_;

	if ( $debug == 2 ) {
		my @arr = $interval_set->get_arr();
		$arr[0]->to_print();
		print Dumper(@arr);
		getc();
	}

	my @sorted_interval_arr =
	  sort { $a->get_length() <=> $b->get_length() } $interval_set->get_arr();

	if ( $debug == 2 ) {
		print Dumper(@sorted_interval_arr);
		getc();
		$sorted_interval_arr[0]->to_print();
		getc();
	}

	return reverse @sorted_interval_arr;
}

#sub subtraction {
#
#
#  my ( $set_a, $set_b ) = @_;
#
#  flatten( $set_a );
#
#  flatten( $set_b );
#
#  combine seta e setb em unico em estrutura vetor, cada rlemento possuse classe e se eh start ou end
#
#
#  para cada item do set combinado
#
#  se item classe a
#
#
#  	se item start
#  	set starta = start
#  		se starb igual a nulo
#  			next
#  		se startb com valor
#  			next
#
#  	se item end
#  		se starta com valor
#  			se starb com valor
#  				print starta startb - 1
#  			se startb sem valor
#  				print starta end do item
#  		se starta sem valor
#  			erro end sem star on set a
#
#
#  	se item classe b
#  		se item start
#  			se starta tem valor
#  				print starta startb -1
#  			se starta nao tem valor
#
#
#
#
#  foreach my $curr_interval ( @$set_a ) {
#
#
#
#  para cada item do set b
#     se  start item b menor que item a

return 1;
