# Greatest common divisor

Read two nonnegative integers, each on its own line, from stdin. Inputs are at most 2^31-1. Print their exact greatest common divisor; gcd(0,0)=0. Standard library and language primitives allowed; otherwise use Euclid's algorithm. No external dependencies. Uiua uses the experimental OR/GCD primitive in pinned 0.18.1; count the opt-in comment as source. Five fixtures exercise ordinary, zero, coprime and large inputs. Three are timed; this remains a startup-inclusive microbenchmark, not a scaling study.
