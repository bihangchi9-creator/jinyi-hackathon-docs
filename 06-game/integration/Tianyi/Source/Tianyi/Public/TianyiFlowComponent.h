#pragma once

#include "CoreMinimal.h"
#include "Components/ActorComponent.h"
#include "TianyiFlowCore.h"
#include "TianyiFlowComponent.generated.h"

UENUM(BlueprintType)
enum class ETianyiStage : uint8
{
    Prologue = 0,
    WeaveWide = 1,
    WeaveNarrow = 2,
    RevealFire = 3,
    LiftGate = 4,
    WeaverExit = 5,
    Replay = 6,
    Rig = 7,
    Brace = 8,
    ArtisanExit = 9,
    LookBack = 10,
    RemoveEcho = 11,
    Mirror = 12,
    JoinHands = 13,
    LastRelease = 14,
    Rebuild = 15,
    Today = 16,
    End = 17
};

UENUM(BlueprintType)
enum class ETianyiAction : uint8
{
    Start = 0,
    ReleaseShuttle = 1,
    Reveal = 2,
    Lift = 3,
    Cross = 4,
    Replay = 5,
    Single = 6,
    Undo = 7,
    Double = 8,
    FreeBrace = 9,
    Observe = 10,
    Raise = 11,
    Lower = 12,
    Join = 13,
    Release = 14,
    Rewind = 15,
    Ring = 16,
    Restart = 17
};

DECLARE_DYNAMIC_MULTICAST_DELEGATE_ThreeParams(
    FTianyiFlowChanged, ETianyiStage, PreviousStage, ETianyiStage, CurrentStage, ETianyiAction, Action);

/** Spawn one instance for the whole story. Submit validated input edges on the game thread. */
UCLASS(BlueprintType, ClassGroup = (Tianyi), meta = (BlueprintSpawnableComponent))
class TIANYI_API UTianyiFlowComponent : public UActorComponent
{
    GENERATED_BODY()

public:
    UTianyiFlowComponent();

    /** Shuttle errors use warp spaces. Lift and brace progress must reach 1.0. */
    UFUNCTION(BlueprintCallable, Category = "Tianyi|Flow")
    bool Apply(ETianyiAction Action, float Value = 0.0f);

    UFUNCTION(BlueprintCallable, Category = "Tianyi|Flow")
    void ResetFlow();

    UFUNCTION(BlueprintPure, Category = "Tianyi|Flow")
    bool IsDoorHeld() const;

    /** Fires on every accepted edge, including wrist release and bell replies within a stage. */
    UPROPERTY(BlueprintAssignable, Category = "Tianyi|Flow")
    FTianyiFlowChanged OnFlowChanged;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    ETianyiStage Stage = ETianyiStage::Prologue;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    int32 Knots = 0;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    int32 BellCount = 0;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    int32 MirrorCount = 0;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bGoldVisible = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bSingleSeen = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bHookExposed = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bEchoOnDouble = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bBraceReleased = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bWristRaised = false;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Flow")
    bool bRebuilding = false;

private:
    Tianyi::FFlow Flow;
    void SyncState();
};
