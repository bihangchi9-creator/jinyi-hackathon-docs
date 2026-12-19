// Standalone. Place outside the UE module. Example:
// c++ -std=c++17 -Wall -Wextra -Werror -I<path-to-header> flow_test.cpp -o /tmp/flow_test
#include "TianyiFlowCore.h"

#include <cstdlib>
#include <iostream>
#include <limits>
#include <tuple>

namespace
{
using Action = Tianyi::EAction;
using Stage = Tianyi::EStage;
using Flow = Tianyi::FFlow;

int Checks = 0;
void Require(bool Good, int Line)
{
    ++Checks;
    if (!Good)
    {
        std::cerr << "FAILED at test line " << Line << '\n';
        std::exit(EXIT_FAILURE);
    }
}
#define EXPECT_RULE(x) Require((x), __LINE__)

auto Snapshot(const Flow& F)
{
    return std::make_tuple(F.Stage, F.Knots, F.BellCount, F.MirrorCount,
        F.GoldVisible, F.SingleSeen, F.HookExposed, F.EchoOnDouble,
        F.BraceReleased, F.WristRaised, F.Rebuilding, F.DoorHeld());
}
void Reject(Flow& F, Action Input, float Value = 0.0f)
{
    const auto Before = Snapshot(F);
    EXPECT_RULE(!F.Apply(Input, Value));
    EXPECT_RULE(Before == Snapshot(F));
}
void Accept(Flow& F, Action Input, Stage Result, float Value = 0.0f)
{
    EXPECT_RULE(F.Apply(Input, Value));
    EXPECT_RULE(F.Stage == Result);
    Flow Copy = F;
    EXPECT_RULE(Copy.Apply(Action::Restart));
    EXPECT_RULE(Snapshot(Copy) == Snapshot(Flow{}));
}
}

int main()
{
    Flow F;
    EXPECT_RULE(F.Stage == Stage::Prologue);
    Reject(F, Action::Cross);
    Accept(F, Action::Start, Stage::WeaveWide);
    Reject(F, Action::Ring);
    Reject(F, Action::ReleaseShuttle, -0.51f);
    Reject(F, Action::ReleaseShuttle, std::numeric_limits<float>::quiet_NaN());
    Accept(F, Action::ReleaseShuttle, Stage::WeaveNarrow, 0.5f);
    Reject(F, Action::Reveal);
    Reject(F, Action::ReleaseShuttle, 0.51f);
    EXPECT_RULE(F.Stage == Stage::WeaveNarrow && F.Knots == 0);
    Accept(F, Action::ReleaseShuttle, Stage::RevealFire, -0.5f);
    Reject(F, Action::Cross);
    Accept(F, Action::Reveal, Stage::LiftGate);
    Reject(F, Action::Lift, 0.95f);
    Accept(F, Action::Lift, Stage::WeaverExit, 1.0f);
    EXPECT_RULE(F.DoorHeld());
    Accept(F, Action::Release, Stage::LiftGate);
    EXPECT_RULE(!F.DoorHeld());
    Reject(F, Action::Cross);
    Accept(F, Action::Lift, Stage::WeaverExit, 1.0f);
    Accept(F, Action::Cross, Stage::Replay);
    EXPECT_RULE(F.Knots == 1 && !F.GoldVisible);
    Reject(F, Action::Cross);
    Reject(F, Action::Double);
    Accept(F, Action::Replay, Stage::Rig);
    Reject(F, Action::Double);
    Reject(F, Action::Undo);
    Reject(F, Action::FreeBrace, 1.0f);
    Accept(F, Action::Single, Stage::Rig);
    EXPECT_RULE(F.GoldVisible && F.SingleSeen && !F.HookExposed && F.DoorHeld());
    Reject(F, Action::Single);
    Reject(F, Action::Double);
    Reject(F, Action::FreeBrace, 1.0f);
    Accept(F, Action::Undo, Stage::Rig);
    EXPECT_RULE(!F.GoldVisible && F.HookExposed && !F.DoorHeld());
    Accept(F, Action::Double, Stage::Brace);
    EXPECT_RULE(F.GoldVisible && F.EchoOnDouble && F.Knots == 1);
    Reject(F, Action::Cross);
    Reject(F, Action::FreeBrace, 0.95f);
    Accept(F, Action::Undo, Stage::Rig);
    Accept(F, Action::Double, Stage::Brace);
    Accept(F, Action::FreeBrace, Stage::ArtisanExit, 1.0f);
    EXPECT_RULE(F.BraceReleased && F.Knots == 1);
    Reject(F, Action::Observe);
    Accept(F, Action::Undo, Stage::Rig);
    Reject(F, Action::Cross);
    Accept(F, Action::Double, Stage::ArtisanExit);
    Accept(F, Action::Cross, Stage::LookBack);
    EXPECT_RULE(F.Knots == 2 && F.GoldVisible);
    Reject(F, Action::Raise);
    Flow Shortcut = F;
    Accept(Shortcut, Action::Undo, Stage::Mirror);
    Accept(F, Action::Observe, Stage::RemoveEcho);
    Reject(F, Action::Join);
    Accept(F, Action::Undo, Stage::Mirror);
    EXPECT_RULE(Snapshot(Shortcut) == Snapshot(F));
    EXPECT_RULE(!F.GoldVisible && !F.EchoOnDouble && F.DoorHeld());
    Reject(F, Action::Join);
    Accept(F, Action::Raise, Stage::JoinHands);
    EXPECT_RULE(F.WristRaised && F.MirrorCount == 1);
    Reject(F, Action::Raise);
    Accept(F, Action::Lower, Stage::JoinHands);
    EXPECT_RULE(!F.WristRaised && F.MirrorCount == 1);
    Reject(F, Action::Join);
    Accept(F, Action::Raise, Stage::JoinHands);
    EXPECT_RULE(F.WristRaised && F.MirrorCount == 2);
    Accept(F, Action::Join, Stage::LastRelease);
    Reject(F, Action::Rewind);
    Accept(F, Action::Release, Stage::Rebuild);
    Reject(F, Action::Release);
    Accept(F, Action::Rewind, Stage::Rebuild);
    EXPECT_RULE(F.Rebuilding);
    Reject(F, Action::Rewind);
    Accept(F, Action::Release, Stage::Today);
    EXPECT_RULE(!F.Rebuilding && F.BellCount == 0);
    Reject(F, Action::Rewind);
    Flow DirectBell = F;
    Accept(DirectBell, Action::Ring, Stage::End);
    for (int Count = 1; Count <= 3; ++Count)
    {
        Accept(F, Action::Ring, Stage::End);
        EXPECT_RULE(F.BellCount == Count && F.Knots == 2);
    }
    Reject(F, Action::Ring);
    Reject(F, Action::Rewind);
    Accept(F, Action::Restart, Stage::Prologue);
    EXPECT_RULE(Snapshot(F) == Snapshot(Flow{}));
    Accept(F, Action::Start, Stage::WeaveWide);
    F.Reset();
    EXPECT_RULE(Snapshot(F) == Snapshot(Flow{}));
    std::cout << "PASS: " << Checks << " checks across all 18 stages.\n";
    return EXIT_SUCCESS;
}
