#pragma once

// Tianyi v5. Gameplay rules only. The host owns pacing, camera, sounds, meshes
// and hit tests. Submit action edges, never one event per rendered frame.
// Cross and Observe are callbacks for a real threshold crossing and sightline.
namespace Tianyi
{
enum class EStage : unsigned char
{
    Prologue, WeaveWide, WeaveNarrow, RevealFire, LiftGate, WeaverExit,
    Replay, Rig, Brace, ArtisanExit, LookBack, RemoveEcho, Mirror, JoinHands,
    LastRelease, Rebuild, Today, End
};

enum class EAction : unsigned char
{
    Start, ReleaseShuttle, Reveal, Lift, Cross, Replay, Single, Undo, Double,
    FreeBrace, Observe, Raise, Lower, Join, Release, Rewind, Ring, Restart
};

struct FFlow
{
    EStage Stage = EStage::Prologue;
    int Knots = 0;        // Save points: the weaver and artisan actually crossed.
    int BellCount = 0;    // Child's reply in the present, capped at three.
    int MirrorCount = 0;  // Distinct wrist raises, independent of BellCount.
    bool GoldVisible = false;
    bool SingleSeen = false;
    bool HookExposed = false;
    bool EchoOnDouble = false;
    bool BraceReleased = false;
    bool WristRaised = false;
    bool Rebuilding = false;

    void Reset() noexcept { *this = FFlow{}; }

    bool DoorHeld() const noexcept
    {
        // Wedge remains after the second crossing even when the echo is removed.
        return Knots >= 2 || GoldVisible || Stage == EStage::WeaverExit;
    }

    // Value is the signed shuttle error in warp-thread spaces, or normalized
    // progress for Lift and FreeBrace. Clamp animation progress in the host.
    // An invalid event returns false without changing the current puzzle.
    bool Apply(EAction Action, float Value = 0.0f) noexcept
    {
        if (Action == EAction::Restart)
        {
            Reset();
            return true;
        }

        switch (Stage)
        {
        case EStage::Prologue:
            if (Action == EAction::Start) return Advance(EStage::WeaveWide);
            break;
        case EStage::WeaveWide:
        case EStage::WeaveNarrow:
            if (Action == EAction::ReleaseShuttle && Value >= -0.5f && Value <= 0.5f)
                return Advance(Stage == EStage::WeaveWide
                    ? EStage::WeaveNarrow : EStage::RevealFire);
            break;
        case EStage::RevealFire:
            if (Action == EAction::Reveal) return Advance(EStage::LiftGate);
            break;
        case EStage::LiftGate:
            if (Action == EAction::Lift && Value == 1.0f)
                return Advance(EStage::WeaverExit);
            break;
        case EStage::WeaverExit:
            if (Action == EAction::Release) return Advance(EStage::LiftGate);
            if (Action == EAction::Cross)
            {
                Knots = 1;
                return Advance(EStage::Replay);
            }
            break;
        case EStage::Replay:
            // The next morning replays the two successful shuttle turns.
            if (Action == EAction::Replay) return Advance(EStage::Rig);
            break;
        case EStage::Rig:
            if (Action == EAction::Single && !GoldVisible)
            {
                SingleSeen = true;
                GoldVisible = true;
                return true;
            }
            if (Action == EAction::Undo && GoldVisible)
            {
                GoldVisible = false;
                HookExposed = true;
                return true;
            }
            if (Action == EAction::Double && HookExposed && !GoldVisible)
            {
                GoldVisible = EchoOnDouble = true;
                return Advance(BraceReleased ? EStage::ArtisanExit : EStage::Brace);
            }
            break;
        case EStage::Brace:
        case EStage::ArtisanExit:
            if (Action == EAction::Undo)
            {
                GoldVisible = EchoOnDouble = false;
                return Advance(EStage::Rig);
            }
            if (Stage == EStage::Brace && Action == EAction::FreeBrace && Value == 1.0f)
            {
                BraceReleased = true;
                return Advance(EStage::ArtisanExit);
            }
            if (Stage == EStage::ArtisanExit && Action == EAction::Cross)
            {
                Knots = 2;
                return Advance(EStage::LookBack);
            }
            break;
        case EStage::LookBack:
            if (Action == EAction::Observe) return Advance(EStage::RemoveEcho);
            // Early discovery may skip the repeated morning from point D.
            if (Action != EAction::Undo) break;
            [[fallthrough]];
        case EStage::RemoveEcho:
            if (Action == EAction::Undo)
            {
                GoldVisible = EchoOnDouble = false;
                return Advance(EStage::Mirror);
            }
            break;
        case EStage::Mirror:
        case EStage::JoinHands:
            // Both rigs consume this same live input. Do not replay a recording.
            if (Action == EAction::Raise && !WristRaised)
            {
                WristRaised = true;
                ++MirrorCount;
                return Advance(EStage::JoinHands);
            }
            if (Action == EAction::Lower && WristRaised)
            {
                WristRaised = false;
                return true;
            }
            if (Action == EAction::Join && WristRaised)
            {
                WristRaised = false;
                return Advance(EStage::LastRelease);
            }
            break;
        case EStage::LastRelease:
            if (Action == EAction::Release) return Advance(EStage::Rebuild);
            break;
        case EStage::Rebuild:
            if (Action == EAction::Rewind && !Rebuilding)
            {
                Rebuilding = true;
                return true;
            }
            if (Action == EAction::Release && Rebuilding)
            {
                Rebuilding = false;
                return Advance(EStage::Today);
            }
            break;
        case EStage::Today:
        case EStage::End:
            // The host plays the paper reveal only upon Today -> End.
            if (Action == EAction::Ring && BellCount < 3)
            {
                ++BellCount;
                return Advance(EStage::End);
            }
            break;
        }
        return false;
    }

private:
    bool Advance(EStage Next) noexcept
    {
        Stage = Next;
        return true;
    }
};
}
