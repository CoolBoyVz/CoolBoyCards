--Legendary Six Samurai - Shiroshige
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Synchro Summon: 1 Warrior Tuner + 1+ non-Tuner "Six Samurai" monsters
	Synchro.AddProcedure(c,aux.FilterBoolFunctionEx(Card.IsRace,RACE_WARRIOR),1,1,Synchro.NonTuner(Card.IsSetCard,SET_SIX_SAMURAI),1,99)
	--Effect 1: If you control another "Six Samurai" monster:
	--You can target 1 opponent's Spell/Trap; banish that target.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_REMOVE)
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.rmcon)
	e1:SetTarget(s.rmtg)
	e1:SetOperation(s.rmop)
	c:RegisterEffect(e1)
	--Effect 2: While this card is face-up on the field, after damage calculation,
	--if your "Six Samurai" monster battled an opponent's monster:
	--You can banish that opponent's monster.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e2:SetCategory(CATEGORY_REMOVE)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e2:SetCode(EVENT_BATTLED)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1,{id,1})
	e2:SetCondition(s.brmcon)
	e2:SetTarget(s.brmtg)
	e2:SetOperation(s.brmop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SIX_SAMURAI}

--Effect 1: Control another "Six Samurai" monster
function s.cfilter(c)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI)
end
function s.rmcon(e,tp,eg,ep,ev,re,r,rp)
	return Duel.IsExistingMatchingCard(s.cfilter,tp,LOCATION_MZONE,0,1,e:GetHandler())
end
function s.rmfilter(c)
	return c:IsType(TYPE_SPELL|TYPE_TRAP) and c:IsAbleToRemove()
end
function s.rmtg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(1-tp) and chkc:IsLocation(LOCATION_SZONE) and s.rmfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.rmfilter,tp,0,LOCATION_SZONE,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectTarget(tp,s.rmfilter,tp,0,LOCATION_SZONE,1,1,nil)
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,g,1,0,0)
end
function s.rmop(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetFirstTarget()
	if tc and tc:IsRelateToEffect(e) then
		Duel.Remove(tc,POS_FACEUP,REASON_EFFECT)
	end
end

--Effect 2: After damage calculation, if your "Six Samurai" monster battled an opponent's monster
function s.brmcon(e,tp,eg,ep,ev,re,r,rp)
	local a=Duel.GetAttacker()
	local d=Duel.GetAttackTarget()
	if not a or not d then return false end
	if a:IsControler(1-tp) then a,d=d,a end
	if a and a:IsControler(tp) and a:IsSetCard(SET_SIX_SAMURAI) and d and d:IsControler(1-tp) and d:IsRelateToBattle() then
		e:SetLabelObject(d)
		return true
	end
	return false
end
function s.brmtg(e,tp,eg,ep,ev,re,r,rp,chk)
	local d=e:GetLabelObject()
	if chk==0 then return d and d:IsAbleToRemove() end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,d,1,0,0)
end
function s.brmop(e,tp,eg,ep,ev,re,r,rp)
	local d=e:GetLabelObject()
	if d and d:IsRelateToBattle() then
		Duel.Remove(d,POS_FACEUP,REASON_EFFECT)
	end
end