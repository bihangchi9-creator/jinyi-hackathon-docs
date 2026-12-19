#pragma once

#include "CoreMinimal.h"
#include "GameFramework/Character.h"
#include "TianyiWalker.generated.h"

class UCameraComponent;
class UTianyiFlowComponent;

DECLARE_DYNAMIC_MULTICAST_DELEGATE_OneParam(FTianyiHandChanged, bool, bPressed);

/** First-person input source. The interaction layer validates targets before applying story events. */
UCLASS()
class TIANYI_API ATianyiWalker : public ACharacter
{
    GENERATED_BODY()

public:
    ATianyiWalker();

    virtual void Tick(float DeltaSeconds) override;
    virtual void UnPossessed() override;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Tianyi|View")
    TObjectPtr<UCameraComponent> FirstPersonCamera;

    UPROPERTY(VisibleAnywhere, BlueprintReadOnly, Category = "Tianyi|Flow")
    TObjectPtr<UTianyiFlowComponent> FlowComponent;

    UPROPERTY(EditDefaultsOnly, BlueprintReadOnly, Category = "Tianyi|View", meta = (ClampMin = "0.01", ClampMax = "5.0"))
    float MouseSensitivity = 0.8f;

    UPROPERTY(VisibleInstanceOnly, BlueprintReadOnly, Transient, Category = "Tianyi|Input")
    bool bHandDown = false;

    UPROPERTY(BlueprintAssignable, Category = "Tianyi|Input")
    FTianyiHandChanged OnHandChanged;

private:
    void SetHandDown(bool bPressed);
};
