#include "TianyiFlowComponent.h"

static_assert(static_cast<uint8>(ETianyiStage::Prologue) == static_cast<uint8>(Tianyi::EStage::Prologue));
static_assert(static_cast<uint8>(ETianyiStage::WeaveWide) == static_cast<uint8>(Tianyi::EStage::WeaveWide));
static_assert(static_cast<uint8>(ETianyiStage::WeaveNarrow) == static_cast<uint8>(Tianyi::EStage::WeaveNarrow));
static_assert(static_cast<uint8>(ETianyiStage::RevealFire) == static_cast<uint8>(Tianyi::EStage::RevealFire));
static_assert(static_cast<uint8>(ETianyiStage::LiftGate) == static_cast<uint8>(Tianyi::EStage::LiftGate));
static_assert(static_cast<uint8>(ETianyiStage::WeaverExit) == static_cast<uint8>(Tianyi::EStage::WeaverExit));
static_assert(static_cast<uint8>(ETianyiStage::Replay) == static_cast<uint8>(Tianyi::EStage::Replay));
static_assert(static_cast<uint8>(ETianyiStage::Rig) == static_cast<uint8>(Tianyi::EStage::Rig));
static_assert(static_cast<uint8>(ETianyiStage::Brace) == static_cast<uint8>(Tianyi::EStage::Brace));
static_assert(static_cast<uint8>(ETianyiStage::ArtisanExit) == static_cast<uint8>(Tianyi::EStage::ArtisanExit));
static_assert(static_cast<uint8>(ETianyiStage::LookBack) == static_cast<uint8>(Tianyi::EStage::LookBack));
static_assert(static_cast<uint8>(ETianyiStage::RemoveEcho) == static_cast<uint8>(Tianyi::EStage::RemoveEcho));
static_assert(static_cast<uint8>(ETianyiStage::Mirror) == static_cast<uint8>(Tianyi::EStage::Mirror));
static_assert(static_cast<uint8>(ETianyiStage::JoinHands) == static_cast<uint8>(Tianyi::EStage::JoinHands));
static_assert(static_cast<uint8>(ETianyiStage::LastRelease) == static_cast<uint8>(Tianyi::EStage::LastRelease));
static_assert(static_cast<uint8>(ETianyiStage::Rebuild) == static_cast<uint8>(Tianyi::EStage::Rebuild));
static_assert(static_cast<uint8>(ETianyiStage::Today) == static_cast<uint8>(Tianyi::EStage::Today));
static_assert(static_cast<uint8>(ETianyiStage::End) == static_cast<uint8>(Tianyi::EStage::End));

static_assert(static_cast<uint8>(ETianyiAction::Start) == static_cast<uint8>(Tianyi::EAction::Start));
static_assert(static_cast<uint8>(ETianyiAction::ReleaseShuttle) == static_cast<uint8>(Tianyi::EAction::ReleaseShuttle));
static_assert(static_cast<uint8>(ETianyiAction::Reveal) == static_cast<uint8>(Tianyi::EAction::Reveal));
static_assert(static_cast<uint8>(ETianyiAction::Lift) == static_cast<uint8>(Tianyi::EAction::Lift));
static_assert(static_cast<uint8>(ETianyiAction::Cross) == static_cast<uint8>(Tianyi::EAction::Cross));
static_assert(static_cast<uint8>(ETianyiAction::Replay) == static_cast<uint8>(Tianyi::EAction::Replay));
static_assert(static_cast<uint8>(ETianyiAction::Single) == static_cast<uint8>(Tianyi::EAction::Single));
static_assert(static_cast<uint8>(ETianyiAction::Undo) == static_cast<uint8>(Tianyi::EAction::Undo));
static_assert(static_cast<uint8>(ETianyiAction::Double) == static_cast<uint8>(Tianyi::EAction::Double));
static_assert(static_cast<uint8>(ETianyiAction::FreeBrace) == static_cast<uint8>(Tianyi::EAction::FreeBrace));
static_assert(static_cast<uint8>(ETianyiAction::Observe) == static_cast<uint8>(Tianyi::EAction::Observe));
static_assert(static_cast<uint8>(ETianyiAction::Raise) == static_cast<uint8>(Tianyi::EAction::Raise));
static_assert(static_cast<uint8>(ETianyiAction::Lower) == static_cast<uint8>(Tianyi::EAction::Lower));
static_assert(static_cast<uint8>(ETianyiAction::Join) == static_cast<uint8>(Tianyi::EAction::Join));
static_assert(static_cast<uint8>(ETianyiAction::Release) == static_cast<uint8>(Tianyi::EAction::Release));
static_assert(static_cast<uint8>(ETianyiAction::Rewind) == static_cast<uint8>(Tianyi::EAction::Rewind));
static_assert(static_cast<uint8>(ETianyiAction::Ring) == static_cast<uint8>(Tianyi::EAction::Ring));
static_assert(static_cast<uint8>(ETianyiAction::Restart) == static_cast<uint8>(Tianyi::EAction::Restart));

UTianyiFlowComponent::UTianyiFlowComponent()
{
    PrimaryComponentTick.bCanEverTick = false;
}

bool UTianyiFlowComponent::Apply(ETianyiAction Action, float Value)
{
    const ETianyiStage Previous = Stage;
    if (!Flow.Apply(static_cast<Tianyi::EAction>(Action), Value))
    {
        return false;
    }

    SyncState();
    OnFlowChanged.Broadcast(Previous, Stage, Action);
    return true;
}

void UTianyiFlowComponent::ResetFlow()
{
    Apply(ETianyiAction::Restart);
}

bool UTianyiFlowComponent::IsDoorHeld() const
{
    return Flow.DoorHeld();
}

void UTianyiFlowComponent::SyncState()
{
    Stage = static_cast<ETianyiStage>(Flow.Stage);
    Knots = Flow.Knots;
    BellCount = Flow.BellCount;
    MirrorCount = Flow.MirrorCount;
    bGoldVisible = Flow.GoldVisible;
    bSingleSeen = Flow.SingleSeen;
    bHookExposed = Flow.HookExposed;
    bEchoOnDouble = Flow.EchoOnDouble;
    bBraceReleased = Flow.BraceReleased;
    bWristRaised = Flow.WristRaised;
    bRebuilding = Flow.Rebuilding;
}
