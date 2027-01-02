--Berfomet the Phantom King
local s,id=GetID()
local CARD_CHIMERA_BEAST=04796100 --Chimera the Flying Mythical Beast
local CARD_CHIMERA_FUSION=63136489 --Chimera Fusion

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Fusion Summon: 2 monsters with different Types (Beast, Fiend, or Illusion)
	Fusion.AddProcMixN(c,true,true,s.matfilter,2)
	--Name becomes "Chimera the Flying Mythical Beast" while on the field or in the GY
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_CHANGE_CODE)
	e1:SetRange(LOCATION_MZONE|LOCATION_GRAVE)
	e1:SetValue(CARD_CHIMERA_BEAST)
	c:RegisterEffect(e1)
	--Effect 1: If this card is Fusion Summoned:
	--You can Special Summon 1 monster from your Deck that mentions "Chimera Fusion".
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SPSUMMON_SUCCESS)
	e2:SetCountLimit(1,id)
	e2:SetCondition(s.spcon)
	e2:SetTarget(s.sptg)
	e2:SetOperation(s.spop)
	c:RegisterEffect(e2)
	--Effect 2: When your opponent activates a card or effect (Quick Effect):
	--You can banish this card from your GY; Fusion Summon 1 Fusion Monster from your Extra Deck
	--that requires a Fiend, Illusion, or Beast monster as material, by shuffling other monsters
	--from your GY and/or banishment as material.
	local fparams={
		fusfilter=s.fusfilter,
		matfilter=aux.FALSE,
		extrafil=s.fextra,
		extraop=Fusion.ShuffleMaterial,
		extratg=s.extratg
	}
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_CHAINING)
	e3:SetRange(LOCATION_GRAVE)
	e3:SetCountLimit(1,{id,1})
	e3:SetCondition(s.fuscon)
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(Fusion.SummonEffTG(fparams))
	e3:SetOperation(Fusion.SummonEffOP(fparams))
	c:RegisterEffect(e3)
end
s.listed_names={CARD_CHIMERA_BEAST,CARD_CHIMERA_FUSION}

--Fusion material: 2 monsters with different Types among Beast, Fiend, Illusion
function s.matfilter(c,fc,sumtype,tp,sub,mg,sg)
	return c:IsRace(RACE_BEAST|RACE_FIEND|RACE_ILLUSION,fc,sumtype,tp)
		and (not sg or not sg:IsExists(s.diff_race,1,c,c:GetRace(fc,sumtype,tp),fc,sumtype,tp))
end
function s.diff_race(c,race,fc,sumtype,tp)
	return (c:GetRace(fc,sumtype,tp)&race)~=0
end

--Effect 1: Fusion Summoned -> Special Summon 1 monster mentioning "Chimera Fusion" from Deck
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	return e:GetHandler():IsSummonType(SUMMON_TYPE_FUSION)
end
function s.spfilter(c,e,tp)
	return c:IsType(TYPE_MONSTER) and c:ListsCode(CARD_CHIMERA_FUSION)
		and c:IsCanBeSpecialSummoned(e,0,tp,false,false)
end
function s.sptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and Duel.IsExistingMatchingCard(s.spfilter,tp,LOCATION_DECK,0,1,nil,e,tp) end
	Duel.SetOperationInfo(0,CATEGORY_SPECIAL_SUMMON,nil,1,tp,LOCATION_DECK)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetLocationCount(tp,LOCATION_MZONE)<=0 then return end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SPSUMMON)
	local g=Duel.SelectMatchingCard(tp,s.spfilter,tp,LOCATION_DECK,0,1,1,nil,e,tp)
	if #g>0 then
		Duel.SpecialSummon(g,0,tp,tp,false,false,POS_FACEUP)
	end
end

--Effect 2: Opponent activates a card or effect -> banish from GY to Fusion Summon by shuffling GY/banished
function s.fuscon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp
end
function s.fusfilter(c)
	return c:IsType(TYPE_FUSION) and c:IsRace(RACE_BEAST|RACE_FIEND|RACE_ILLUSION)
		and (c.material_race and (c.material_race&(RACE_BEAST|RACE_FIEND|RACE_ILLUSION))~=0
			or c:ListsCode(CARD_CHIMERA_BEAST) or c:IsCode(CARD_CHIMERA_BEAST))
end
function s.fextra(e,tp,mg)
	return Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToDeck),tp,LOCATION_GRAVE|LOCATION_REMOVED,0,e:GetHandler())
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_TODECK,nil,0,tp,LOCATION_GRAVE|LOCATION_REMOVED)
end