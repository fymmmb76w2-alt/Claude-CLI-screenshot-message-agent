#!/usr/bin/perl
# usage: office_text.pl pptx|notes|xlsx <file>     prints the text of a presentation (by slide), only its speaker notes, or a workbook (by row)
# Reads the zip parts through `unzip -p`; core Perl only. Every part is read up to 20 MB.
use strict; use warnings;
my ($kind, $file) = @ARGV;
sub part { open(my $h, '-|', 'unzip', '-p', $file, $_[0]) or return ''; local $/ = \20000000; my $x = <$h>; close $h; defined $x ? $x : '' }
sub plain { my $s = shift; $s =~ s/<[^>]*>//g; $s =~ s/&lt;/</g; $s =~ s/&gt;/>/g; $s =~ s/&quot;/"/g; $s =~ s/&apos;/'/g; $s =~ s/&#(\d+);/$1 < 1114112 ? do { my $c = chr($1); utf8::encode($c) if $1 > 127; $c } : ''/ge; $s =~ s/&amp;/&/g; $s }
open(my $l, '-|', 'unzip', '-Z1', $file) or exit 1; my @names = map { chomp; $_ } <$l>; close $l;
sub numbered { my $re = shift; map { $_->[1] } sort { $a->[0] <=> $b->[0] } map { /$re/ ? [$1, $_] : () } @names }
my $out = 0;
if ($kind eq 'pptx' || $kind eq 'notes') {
  my %notes; # the numbers of notes and slides differ: the link is in the .rels file
  for my $q (numbered(qr{^ppt/notesSlides/notesSlide(\d+)\.xml$})) {
    my ($m) = $q =~ /(\d+)\.xml$/; $notes{$1} = $q if part("ppt/notesSlides/_rels/notesSlide$m.xml.rels") =~ m{slides/slide(\d+)\.xml};
  }
  for my $p (numbered(qr{^ppt/slides/slide(\d+)\.xml$})) {
    my ($n) = $p =~ /(\d+)\.xml$/; my @t;
    for my $q ($kind eq 'pptx' ? $p : (), $notes{$n} || ()) {
      my $x = part($q); $x =~ s{<a:fld .*?</a:fld>}{}gs if $q ne $p; # the slide number is not a note
      push @t, "Notes:" if $q ne $p && $x =~ m{<a:t[^>]*>[^<]*\S[^<]*</a:t>};
      while ($x =~ m{<a:p[ >](.*?)</a:p>}gs) { my $y = $1; my $s = join '', map { plain($_) } $y =~ m{<a:t[^>]*>(.*?)</a:t>}gs; push @t, $s if $s =~ /\S/ }
    }
    next if !@t && $kind eq 'notes';
    print "Slide $n\n", join("\n", @t), "\n\n"; $out += @t;
  }
} elsif ($kind eq 'xlsx') {
  my @s; my $x = part('xl/sharedStrings.xml');
  while ($x =~ m{<si>(.*?)</si>}gs) { my $y = $1; push @s, join '', map { plain($_) } $y =~ m{<t[^>]*>(.*?)</t>}gs }
  for my $p (numbered(qr{^xl/worksheets/sheet(\d+)\.xml$})) {
    my ($n) = $p =~ /(\d+)\.xml$/; print "Sheet $n\n"; $x = part($p);
    while ($x =~ m{<row[^>]*>(.*?)</row>}gs) {
      my ($r, @c) = ($1);
      while ($r =~ m{<c ([^>]*?)(?:/>|>(.*?)</c>)}gs) {
        my ($a, $b) = ($1, defined $2 ? $2 : ''); my ($ref) = $a =~ /r="([A-Z]+\d+)"/; $ref = '' unless defined $ref;
        my ($v) = $b =~ m{<v>(.*?)</v>}s; $v = plain($1) if !defined $v && $b =~ m{<t[^>]*>(.*?)</t>}s; next unless defined $v;
        $v = $a =~ /t="s"/ ? (defined $s[$v] ? $s[$v] : '') : plain($v); my ($f) = $b =~ m{<f[^>]*>(.+?)</f>}s;
        push @c, "$ref: $v" . (defined $f ? ' [=' . plain($f) . ']' : '') if $v =~ /\S/;
      }
      if (@c) { print join(' | ', @c), "\n"; $out++ }
    }
    print "\n";
  }
}
exit($out ? 0 : 1);
