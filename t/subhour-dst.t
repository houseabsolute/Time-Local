use strict;
use warnings;
use POSIX ();
use Test::More 0.96;
use Time::Local
    qw(timelocal timelocal_modern timelocal_posix timelocal_nocheck);

plan skip_all => 'POSIX::tzset unavailable on this platform'
    unless eval { POSIX::tzset(); 1 };

subtest 'Lord Howe half-hour backward transition' => sub {
    local $ENV{TZ} = 'Australia/Lord_Howe';
    POSIX::tzset();

    # The two epochs for 2025-04-06 01:45 differ by 30 minutes.
    # Skip when the platform does not interpret this IANA TZ name.
    my @early = localtime(1743864300);
    my @late  = localtime(1743866100);
    plan skip_all => 'Australia/Lord_Howe zone data unavailable'
        unless join( ',', @early[ 0 .. 5 ] ) eq '0,45,1,6,3,125'
        && join( ',', @late[ 0 .. 5 ] ) eq '0,45,1,6,3,125';

    my @cases = (
        [ 0,  30, 1, 6, 3, 1743863400 ],
        [ 0,  45, 1, 6, 3, 1743864300 ],
        [ 59, 59, 1, 6, 3, 1743865199 ],
        [ 0,  0,  2, 6, 3, 1743867000 ],
        [ 0,  15, 2, 6, 3, 1743867900 ],
        [ 59, 29, 2, 6, 3, 1743868799 ],
        [ 0,  15, 2, 5, 9, 1759592700 ],
    );
    for my $case (@cases) {
        my ( $s, $m, $h, $d, $mo, $epoch ) = @$case;
        is(
            timelocal( $s, $m, $h, $d, $mo, 125 ), $epoch,
            "timelocal @$case"
        );
        is(
            timelocal_posix( $s, $m, $h, $d, $mo, 125 ), $epoch,
            "posix @$case"
        );
        is(
            timelocal_modern( $s, $m, $h, $d, $mo, 2025 ), $epoch,
            "modern @$case"
        );
        is(
            timelocal_nocheck( $s, $m, $h, $d, $mo, 125 ), $epoch,
            "nocheck @$case"
        );
    }
    is(
        timelocal_modern( 0.25, 45, 1, 6, 3, 2025 ), 1743864300.25,
        'fractional overlap second'
    );
};
POSIX::tzset();

subtest 'Paris one-hour transition controls' => sub {
    local $ENV{TZ} = 'Europe/Paris';
    POSIX::tzset();
    my @early = localtime(1761438600);
    my @late  = localtime(1761442200);
    plan skip_all => 'Europe/Paris zone data unavailable'
        unless join( ',', @early[ 0 .. 5 ] ) eq '0,30,2,26,9,125'
        && join( ',', @late[ 0 .. 5 ] ) eq '0,30,2,26,9,125';
    is(
        timelocal_modern( 0, 30, 2, 26, 9, 2025 ), 1761438600,
        'earliest ambiguous hour'
    );
    is(
        timelocal_modern( 0, 15, 3, 26, 9, 2025 ), 1761444900,
        'ordinary after fallback'
    );
    is(
        timelocal_modern( 0, 15, 2, 30, 2, 2025 ), 1743297300,
        'nonexistent advances through gap'
    );
};
POSIX::tzset();
done_testing();
