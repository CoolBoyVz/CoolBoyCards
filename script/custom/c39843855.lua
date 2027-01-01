--Shadow Six Samurai - Mitsuhide
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local CARD_SHADOW_SHIEN=01828513 --Shadow of the Six Samurai - Shien

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Xyz Summon: 2 Level 5 "Six Samurai" monsters with different names
	--You can also Xyz Summon this card by using a "Shadow of the Six Samurai - Shien" you control as material.
	Xyz.AddProcedure(c,s.matfilter,5,2,s.ovfilter,aux.Stringid(id,0),2,nil,false,s.xyzcheck) --str1 in .cdb
	--Effect 1: When your opponent activates a Spell or Trap: You can detach 1 material from this card;
	--negate the activation, and if you do, add that card to your hand.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetCategory(CATEGORY_NEGATE|CATEGORY_TOHAND)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e1:SetCode(EVENT_CHAINING)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1,id)
	e1:SetCondition(s.negcon)
	e1:SetCost(s.negcost)
	e1:SetTarget(s.negtg)
	e1:SetOperation(s.negop)
	c:RegisterEffect(e1)
	--Effect 2: If this card would be destroyed, you can destroy another face-up "Six Samurai" monster you control instead.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.desreptg)
	e2:SetOperation(s.desrepop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SIX_SAMURAI}
s.listed_names={CARD_SHADOW_SHIEN}

function s.matfilter(c)
	return c:IsSetCard(SET_SIX_SAMURAI)
end
function s.xyzcheck(g,tp,xyz)
	return g:GetClassCount(Card.GetCode)==#g
end
function s.ovfilter(c,tp,lc)
	return c:IsFaceup() and c:IsSummonCode(lc,SUMMON_TYPE_XYZ,tp,CARD_SHADOW_SHIEN)
end

--Effect 1: Opponent activates Spell/Trap -> detach 1, negate activation, add it to your hand
function s.negcon(e,tp,eg,ep,ev,re,r,rp)
	return rp==1-tp and re:IsActiveType(TYPE_SPELL|TYPE_TRAP) and Duel.IsChainNegatable(ev)
end
function s.negcost(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():CheckRemoveOverlayCard(tp,1,REASON_COST) end
	e:GetHandler():RemoveOverlayCard(tp,1,1,REASON_COST)
end
function s.negtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_NEGATE,eg,1,0,0)
	local rc=re:GetHandler()
	if rc:IsRelateToEffect(re) then
		Duel.SetOperationInfo(0,CATEGORY_TOHAND,eg,1,0,0)
	end
end
function s.negop(e,tp,eg,ep,ev,re,r,rp)
	local rc=re:GetHandler()
	if Duel.NegateActivation(ev) and rc:IsRelateToEffect(re) then
		rc:CancelToGrave()
		Duel.SendtoHand(rc,tp,REASON_EFFECT)
	end
end

--Effect 2: Destroy another face-up "Six Samurai" monster you control instead
function s.repfilter(c,e)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI) and c:IsType(TYPE_MONSTER)
		and not c:IsStatus(STATUS_DESTROY_CONFIRMED|STATUS_BATTLE_DESTROYED)
		and c:IsDestructable(e)
end
function s.desreptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return not c:IsReason(REASON_REPLACE)
		and Duel.IsExistingMatchingCard(s.repfilter,tp,LOCATION_MZONE,0,1,c,e) end
	if Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,2)) then --str3 in .cdb
		Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESREPLACE)
		local g=Duel.SelectMatchingCard(tp,s.repfilter,tp,LOCATION_MZONE,0,1,1,c,e)
		e:SetLabelObject(g:GetFirst())
		g:GetFirst():SetStatus(STATUS_DESTROY_CONFIRMED,true)
		return true
	end
	return false
end
function s.desrepop(e,tp,eg,ep,ev,re,r,rp)
	local tc=e:GetLabelObject()
	tc:SetStatus(STATUS_DESTROY_CONFIRMED,false)
	Duel.Destroy(tc,REASON_EFFECT|REASON_REPLACE)
end