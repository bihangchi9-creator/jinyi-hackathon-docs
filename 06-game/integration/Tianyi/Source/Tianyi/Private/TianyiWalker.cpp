#include "TianyiWalker.h"

#include "Camera/CameraComponent.h"
#include "Components/CapsuleComponent.h"
#include "GameFramework/CharacterMovementComponent.h"
#include "GameFramework/PlayerController.h"
#include "InputCoreTypes.h"
#include "TianyiFlowComponent.h"

ATianyiWalker::ATianyiWalker()
{
    PrimaryActorTick.bCanEverTick = true;
    constexpr float HalfHeight = 87.5f;
    GetCapsuleComponent()->InitCapsuleSize(34.0f, HalfHeight);
    BaseEyeHeight = 160.0f - HalfHeight;
    FirstPersonCamera = CreateDefaultSubobject<UCameraComponent>(TEXT("FirstPersonCamera"));
    FirstPersonCamera->SetupAttachment(GetCapsuleComponent());
    FirstPersonCamera->SetRelativeLocation(FVector(0.0, 0.0, BaseEyeHeight));
    FirstPersonCamera->bUsePawnControlRotation = true;
    bUseControllerRotationPitch = false;
    bUseControllerRotationYaw = true;
    bUseControllerRotationRoll = false;
    GetCharacterMovement()->bOrientRotationToMovement = false;
    GetCharacterMovement()->MaxWalkSpeed = 270.0f;
    FlowComponent = CreateDefaultSubobject<UTianyiFlowComponent>(TEXT("FlowComponent"));
}

void ATianyiWalker::Tick(float DeltaSeconds)
{
    Super::Tick(DeltaSeconds);
    APlayerController* PC = Cast<APlayerController>(GetController());
    if (!PC || !PC->IsLocalController())
    {
        SetHandDown(false);
        return;
    }

    // Mouse deltas already accumulate over one frame.
    float MouseX = 0.0f;
    float MouseY = 0.0f;
    PC->GetInputMouseDelta(MouseX, MouseY);
    AddControllerYawInput(MouseX * MouseSensitivity);
    AddControllerPitchInput(-MouseY * MouseSensitivity);

    const int32 Forward = int32(PC->IsInputKeyDown(EKeys::W)) - int32(PC->IsInputKeyDown(EKeys::S));
    const int32 Right = int32(PC->IsInputKeyDown(EKeys::D)) - int32(PC->IsInputKeyDown(EKeys::A));
    if (Forward || Right)
    {
        const FVector Direction = GetActorForwardVector() * double(Forward)
            + GetActorRightVector() * double(Right);
        AddMovementInput(Direction.GetSafeNormal());
    }

    // Preserve both edges of a short tap even when they arrive in one frame.
    const bool bDownNow = PC->IsInputKeyDown(EKeys::LeftMouseButton);
    if (!bHandDown && PC->WasInputKeyJustPressed(EKeys::LeftMouseButton))
    {
        SetHandDown(true);
    }
    else if (bHandDown && PC->WasInputKeyJustReleased(EKeys::LeftMouseButton))
    {
        SetHandDown(false);
    }
    SetHandDown(bDownNow);
}

void ATianyiWalker::UnPossessed()
{
    SetHandDown(false);
    Super::UnPossessed();
}

void ATianyiWalker::SetHandDown(bool bPressed)
{
    if (bHandDown != bPressed)
    {
        bHandDown = bPressed;
        OnHandChanged.Broadcast(bPressed);
    }
}
