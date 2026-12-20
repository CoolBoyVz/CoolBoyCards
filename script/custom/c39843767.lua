--Aroma Shrine
local s,id=GetID()
local AROMA_SET=SET_AROMA or 0xc9
local CARD_HUMID_WINDS=92266279
local CARD_DRIED_WINDS=15177750
local CARD_BLESSED_WINDS=52248570

function s.initial_effect(c)
	--You can only control 1 "Aroma Shrine"
	c:SetUniqueOnField(1,0,id)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Each player that does not control "Dried Winds", "Humid Winds", or "Blessed Winds" must pay 100 LP for each card you control to activate a S/T or monster effect
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD)
	e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e1:SetCode(EFFECT_ACTIVATE_COST)
	e1:SetRange(LOCATION_SZONE)
	e1:SetTargetRange(1,1)
	e1:SetCost(s.actcostchk)
	e1:SetTarget(s.actcosttg)
	e1:SetOperation(s.actcostop)
	c:RegisterEffect(e1)
	--Once per turn: send 1 Plant from hand to GY, target 1 face-up monster; negate & cannot attack directly, Special Summon the sent monster when it leaves the field
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e2:SetCategory(CATEGORY_DISABLE|CATEGORY_SPECIAL_SUMMON)
	e2:SetType(EFFECT_TYPE_IGNITION)
	e2:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e2:SetRange(LOCATION_SZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.cost)
	e2:SetTarget(s.target)
	e2:SetOperation(s.operation)
	c:RegisterEffect(e2)
end
s.listed_series={AROMA_SET}
s.listed_names={CARD_HUMID_WINDS,CARD_DRIED_WINDS,CARD_BLESSED_WINDS}

--Effect 1: LP activation tax
function s.windsfilter(c)
	return c:IsFaceup() and c:IsCode(CARD_HUMID_WINDS,CARD_DRIED_WINDS,CARD_BLESSED_WINDS)
end
function s.tax_amount(e)
	return Duel.GetFieldGroupCount(e:GetHandlerPlayer(),LOCATION_ONFIELD,0)*100
end
function s.actcosttg(e,te,tp)
	return (te:IsActiveType(TYPE_SPELL|TYPE_TRAP) or te:IsActiveType(TYPE_MONSTER))
		and not Duel.IsExistingMatchingCard(s.windsfilter,tp,LOCATION_ONFIELD,0,1,nil)
end
function s.actcostchk(e,te_or_c,tp)
	local ct=s.tax_amount(e)
	return ct<=0 or Duel.CheckLPCost(tp,ct)
end
function s.actcostop(e,tp,eg,ep,ev,re,r,rp)
	local ct=s.tax_amount(e)
	if ct>0 then
		Duel.PayLPCost(tp,ct)
	end
end

--Effect 2: Cost (send 1 Plant from hand to GY) & track sent monster
function s.cfilter(c)
	return c:IsRace(RACE_PLANT) and c:IsType(TYPE_MONSTER) and c:IsAbleToGraveAsCost()
end
function s.cost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_HAND,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TOGRAVE)
	local g=Duel.SelectMatchingCard(tp,s.cfilter,tp,LOCATION_HAND,0,1,1,nil)
	local sc=g:GetFirst()
	Duel.SendtoGrave(g,REASON_COST)
	e:SetLabelObject(sc)
end
function s.target(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsLocation(LOCATION_MZONE) and chkc:IsFaceup() end
	if chk==0 then return Duel.IsExistingTarget(Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_FACEUP)
	local g=Duel.SelectTarget(tp,Card.IsFaceup,tp,LOCATION_MZONE,LOCATION_MZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_DISABLE,g,1,0,0)
end
function s.operation(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	local sc=e:GetLabelObject()
	if not tc or not tc:IsRelateToEffect(e) or tc:IsFacedown() then return end
	--Cannot attack directly
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_CLIENT_HINT)
	e1:SetCode(EFFECT_CANNOT_DIRECT_ATTACK)
	e1:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e1)
	--Negate its effects on the field
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetCode(EFFECT_DISABLE)
	e2:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e2)
	local e3=Effect.CreateEffect(c)
	e3:SetType(EFFECT_TYPE_SINGLE)
	e3:SetCode(EFFECT_DISABLE_EFFECT)
	e3:SetValue(RESET_TURN_SET)
	e3:SetReset(RESET_EVENT|RESETS_STANDARD)
	tc:RegisterEffect(e3)
	--Special Summon the sent Plant monster when the targeted monster leaves the field (even if this card leaves the field)
	if sc and sc:IsLocation(LOCATION_GRAVE) then
		local fid=tc:GetFieldID()
		tc:RegisterFlagEffect(id,RESET_EVENT|RESETS_STANDARD,0,1,fid)
		sc:RegisterFlagEffect(id+1,RESET_EVENT|RESETS_STANDARD,0,1,fid)
		local e4=Effect.CreateEffect(c)
		e4:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
		e4:SetCode(EVENT_LEAVE_FIELD)
		e4:SetLabel(fid)
		e4:SetLabelObject(sc)
		e4:SetCondition(s.spcon)
		e4:SetOperation(s.spop)
		Duel.RegisterEffect(e4,tp)
	end
end
function s.spcon(e,tp,eg,ep,ev,re,r,rp)
	local fid=e:GetLabel()
	local sc=e:GetLabelObject()
	if not sc or sc:GetFlagEffectLabel(id+1)~=fid then
		e:Reset()
		return false
	end
	return eg:IsExists(function(c) return c:GetFieldID()==fid end,1,nil)
end
function s.spop(e,tp,eg,ep,ev,re,r,rp)
	local sc=e:GetLabelObject()
	if sc and sc:IsLocation(LOCATION_GRAVE) and Duel.GetLocationCount(tp,LOCATION_MZONE)>0
		and sc:IsCanBeSpecialSummoned(e,0,tp,false,false) then
		Duel.SpecialSummon(sc,0,tp,tp,false,false,POS_FACEUP)
	end
	e:Reset()
end