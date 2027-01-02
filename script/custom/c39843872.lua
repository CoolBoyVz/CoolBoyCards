--Berfomet, the Phantom Beast
local s,id=GetID()
local CARD_GAZELLE=05818798 --Gazelle the King of Mythical Beasts
local CARD_CHIMERA_FUSION=63136489 --Chimera Fusion

function s.initial_effect(c)
	--(This card's name is always treated as "Gazelle the King of Mythical Beasts".)
	--Also set Alias Card in DataEditorX to 05818798 if you want the rule-name treat everywhere.
	--Effect 1: If you control a Beast, Fiend, or Illusion monster, and this card is in your hand (Quick Effect):
	--You can Fusion Summon 1 monster from your Extra Deck using monsters from your hand or field, including this card.
	local fparams={
		gc=Fusion.ForcedHandler,
		matfilter=s.matfilter
	}
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_FREE_CHAIN)
	e1:SetRange(LOCATION_HAND)
	e1:SetHintTiming(0,TIMINGS_CHECK_MONSTER|TIMING_MAIN_END)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.fuscon)
	e1:SetTarget(Fusion.SummonEffTG(fparams))
	e1:SetOperation(Fusion.SummonEffOP(fparams))
	c:RegisterEffect(e1)
	--Effect 2: If this card is Normal or Special Summoned:
	--You can add 1 "Chimera Fusion" or card that mentions it from your GY or banishment to your hand.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_TOHAND)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
end
s.listed_names={CARD_GAZELLE,CARD_CHIMERA_FUSION}

--Effect 1: Control a Beast, Fiend, or Illusion monster
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsRace,RACE_BEAST|RACE_FIEND|RACE_ILLUSION),tp,LOCATION_MZONE,0,1,nil)
end
function s.matfilter(c)
	return c:IsLocation(LOCATION_HAND|LOCATION_MZONE)
end

--Effect 2: Add 1 "Chimera Fusion" or card that mentions it from GY or banishment to hand
function s.thfilter(c)
	return (c:IsCode(CARD_CHIMERA_FUSION) or c:ListsCode(CARD_CHIMERA_FUSION))
		and not (c:IsLocation(LOCATION_REMOVED) and c:IsFacedown())
		and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,aux.NecroValleyFilter(s.thfilter),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end