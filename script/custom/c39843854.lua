--Shadow Shien's Castle of Mist
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SHIEN=0x20
local COUNTER_BUSHIDO=0x3

function s.initial_effect(c)
	c:EnableCounterPermit(COUNTER_BUSHIDO)
	--Activate
	local e0=Effect.CreateEffect(c)
	e0:SetType(EFFECT_TYPE_ACTIVATE)
	e0:SetCode(EVENT_FREE_CHAIN)
	c:RegisterEffect(e0)
	--Effect 1: Each time a "Six Samurai" monster is Normal or Special Summoned,
	--place 1 Bushido Counter on this card.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetRange(LOCATION_FZONE)
	e1:SetOperation(s.ctop)
	c:RegisterEffect(e1)
	local e1b=e1:Clone()
	e1b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e1b)
	--Effect 2: "Six Samurai" and "Shien" monsters you control gain 100 ATK
	--for each Bushido Counter on your field.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD)
	e2:SetCode(EFFECT_UPDATE_ATTACK)
	e2:SetRange(LOCATION_FZONE)
	e2:SetTargetRange(LOCATION_MZONE,0)
	e2:SetTarget(s.atktg)
	e2:SetValue(s.atkval)
	c:RegisterEffect(e2)
	--Effect 3: (Quick Effect): You can remove 10 Bushido Counters from this card,
	--then target 1 "Six Samurai" monster you control that was Special Summoned from the Extra Deck;
	--this turn, monsters with more ATK than that monster cannot be Special Summoned.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_FZONE)
	e3:SetCountLimit(1,id)
	e3:SetCost(s.limcost)
	e3:SetTarget(s.limtg)
	e3:SetOperation(s.limop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_SIX_SAMURAI,SET_SHIEN}
s.counter_place_list={COUNTER_BUSHIDO}

--Effect 1: Place 1 Bushido Counter each time a "Six Samurai" monster is Normal/Special Summoned
function s.ctfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI)
end
function s.ctop(e,tp,eg,ep,ev,re,r,rp)
	if eg:IsExists(s.ctfilter,1,nil) then
		e:GetHandler():AddCounter(COUNTER_BUSHIDO,1)
	end
end

--Effect 2: +100 ATK per Bushido Counter on your field
function s.atktg(e,c)
	return c:IsSetCard(SET_SIX_SAMURAI) or c:IsSetCard(SET_SHIEN)
end
function s.atkval(e,c)
	return Duel.GetCounter(e:GetHandlerPlayer(),1,0,COUNTER_BUSHIDO)*100
end

--Effect 3: Remove 10 Bushido Counters -> lock Special Summons with more ATK than target
function s.limcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsCanRemoveCounter(tp,COUNTER_BUSHIDO,10,REASON_COST) end
	c:RemoveCounter(tp,COUNTER_BUSHIDO,10,REASON_COST)
end
function s.limfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI) and c:IsSummonLocation(LOCATION_EXTRA)
end
function s.limtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_MZONE) and s.limfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.limfilter,tp,LOCATION_MZONE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_TARGET)
	Duel.SelectTarget(tp,s.limfilter,tp,LOCATION_MZONE,0,1,1,nil)
end
function s.limop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) and tc:IsFaceup() then
		local atk=tc:GetAttack()
		local e1=Effect.CreateEffect(e:GetHandler())
		e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
		e1:SetType(EFFECT_TYPE_FIELD)
		e1:SetProperty(EFFECT_FLAG_PLAYER_TARGET|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_CANNOT_SPECIAL_SUMMON)
		e1:SetTargetRange(1,1)
		e1:SetLabel(atk)
		e1:SetTarget(s.splimit)
		e1:SetReset(RESET_PHASE|PHASE_END)
		Duel.RegisterEffect(e1,tp)
	end
end
function s.splimit(e,c)
	return c:IsType(TYPE_MONSTER) and c:GetAttack()>e:GetLabel()
end