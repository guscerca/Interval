#!/bin/env perl
use strict;

use IntervalSet;
use Interval;
use IntervalUtils;

my $intervalSet = IntervalSet::new();
$intervalSet->read( "test_interval_lib.INPUT" );
print "To print:\n";
$intervalSet->to_print();

print "\n\n\n";
print "Intervals in the set contained by the interval(10,40):\n";
my $myInterval = Interval::new("my",10,40);

foreach my $inter (  $intervalSet->items_contained_by( $myInterval ) ){
	$inter->to_print();
}


print "\n\n\n";
print "Intervals in the set containing the interval(15,20):\n";
$myInterval = Interval::new("my",15,20);

foreach my $inter (  $intervalSet->contains( $myInterval ) ){
	$inter->to_print();
}

print "\n\n\n";
print "Overlaps with interval(15,21):\n";
$myInterval = Interval::new("my",15,21);

my ($ref_intervals, $ref_lengths) =  $intervalSet->overlap_lengths( $myInterval );

for( my $ind = 0; $ind <= scalar( @{$ref_intervals} ); $ind++ ){
	if( $ref_intervals->[$ind] != 0 ){
		$ref_intervals->[$ind]->to_print();
		print "\tLength of overlap:" . $ref_lengths->[$ind] . "\n";
	}	
}

print "\n\n\n";
print "Stacking non-overlapping intervals:\n";

my @stack =  IntervalUtils::stack( $intervalSet );

my $cont_layer = 1;
foreach my $cur_layer ( @stack ){
	print "Layer $cont_layer:\n";
	$cur_layer->to_print();
	print "\n\n";
	$cont_layer++;
}