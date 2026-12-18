package App::SeismicUnixGui::developer::code::sunix::sfdoc;

use strict;
use warnings;
use File::Spec;

sub new { bless {}, shift }

sub read_document {

    my ($self, $program) = @_;

    die "Expected a Madagascar program name such as sfget\n"
        unless defined $program && $program =~ /\Asf[A-Za-z0-9_]+\z/;

    # Locate the Madagascar documentation directory.
    my $dir;

    if (defined $ENV{SF_DOC_DIR} && length $ENV{SF_DOC_DIR}) {

        $dir = $ENV{SF_DOC_DIR};

    }
    else {

        my $RSFROOT = $ENV{RSFROOT};

        die "Environment variable RSFROOT is not defined\n"
            unless defined $RSFROOT && length $RSFROOT;

        $dir = File::Spec->catdir(
            $RSFROOT,
            'share',
            'doc',
            'madagascar',
            'txt'
        );
    }

    die "Documentation directory does not exist: $dir\n"
        unless -d $dir;

    my $path = File::Spec->catfile($dir, "$program.txt");

    open my $fh, '<', $path or die "Cannot read $path: $!\n";

    my @lines = <$fh>;

    close $fh or die "Cannot close $path: $!\n";

    s/\r?\n\z// for @lines;

    return \@lines;
}

# Keep the two arrays aligned, including parameters with no default.
sub parameters {

    my ($self, $lines) = @_;
    my (@names, @values);
    my $inside = 0;

    for my $line (@$lines) {
        if ($line =~ /^\s*(?:\[PARAMETERS\]|PARAMETERS)\s*$/) {
            $inside = 1;
            next;
        }
        next unless $inside;
        last if $line =~ /^\s*(?:\[[A-Z][A-Z0-9 _-]*\]|[A-Z][A-Z ]*)\s*$/;

        my ($name, $value);

        if ($line =~ /^\s*[^|]+\|\s*([^|\s]+)\s*\|\s*=\s*([^|]*)/) {
            ($name, $value) = ($1, $2);
            $value =~ s/\s+\z//;
        } elsif ($line =~ /^\s*\S+\s+([\w#]+)\s*=([^\s\[]*)/) {
            ($name, $value) = ($1, $2);
        } else {
            next;
        }

        push @names, $name;
        push @values, $value;
    }

    return { _names => \@names, _values => \@values };
}

1;