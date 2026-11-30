use crate::{GlobalContext};

/// An optimization pass that merges processes that are watching the same registers.
///
/// The optimization pass merges VIR basic blocks based on the intersections of the
/// registers watched (watch conditions).
/// We visit each combination of basic blocks with a watch terminator.
/// If one set of conditions contains or is equal the other we merge the basic blocks.
/// Merging is done by adding the less constrained conditions to the more constrained.
/// The intersecting conditions can now be removed from the less constrained basic block.
/// The potential effects of these rules are:
///  - remove a block when conditions are equal (reducing)
///  - reduce the amount of conditions watched (reducing)
///  - possibly duplicating the amount of instructions per basic block (increasing)
/// This means that we may explode in our instructions and thus our binary size.
///
/// TODO: reason about if we always get the optimal solution (Church-Rosser)
///
/// The pass does this in the following way:
/// a <- Filter all basic blocks with watch terminators
/// x <- Pick first watch terminator
/// y <- for all basic blocks after x
///  if conditions of x == y -> merge y into x & remove y
///  if conditions of x are a subset of y -> merge x into y && prune y with x
///  if conditions of y are a subset of x -> merge y into x && prune x with y
///  if conditions if x and y intersect -> do nothing (we avoid making 3 basic blocks from 2)
///  if conditions are disjoint -> do nothing (nothing to merge)
/// pick next x
///
/// merge a into b:
/// combine the instructions (TODO ssa? order?)
/// combine temporal regions (TODO implications of time?)
/// leave terminator of b
///
/// prune a with b:
/// remove all conditions of b from a
///
/// remove y:
/// remove the basic block from the ir
///
/// --- BASIC EXAMPLE ---
/// BEFORE.vir
/// proc always {
/// *TR0:
///   %t0 = prb $x/0
///   %t1 = drv $r/1, %t0
///   watch [$x/0], <TR0>
/// }
/// proc always {
/// *TR0:
///   %t0 = prb $x/0
///   %t1 = drv $r/1, %t0
///   watch [$x/0], <TR0>
/// }
///
/// AFTER.vir
/// proc always {
/// *TR0:
///   %t0 = prb $x/0
///   %t1 = drv $r/1, %t0
///   %t2 = prb $x/0
///   %t3 = drv $r/1, %t2
///   watch [$x/0], <TR0>
/// }
///
/// AFTER.vir after common subexpr elim
/// proc always {
/// *TR0:
///   %t0 = prb $x/0
///   %t1 = drv $r/1, %t0
///   %t2 = drv $r/1, %t0
///   watch [$x/0], <TR0>
/// }
///
/// MORE EXAMPLES IN tests/optimize/merge_watch_conditions/

pub fn merge_watch_conditions(
    gl: &mut GlobalContext,
) {
    todo!("")
}



