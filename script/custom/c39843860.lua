--Supreme Six Samurai - Sasaki
local s,id=GetID()
local SET_SUPREME_SIX_SAMURAI=0xfab
local SET_SIX_SAMURAI=0x3d

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Link Summon: 2+ "Six Samurai" monsters
	Link.AddProcedure(c,s.matfilter,2,3)
	--Effect 1: Unaffected by your opponent's card effects.
	local e1=Effect.CreateEffect(c)
	e1:SetType(EFFECT_TYPE_SINGLE)
	e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e1:SetCode(EFFECT_IMMUNE_EFFECT)
	e1:SetRange(LOCATION_MZONE)
	e1:SetValue(s.efilter)
	c:RegisterEffect(e1)
	--Effect 2: If a "Six Samurai" monster(s) this card points to would be destroyed by a card effect,
	--you can send this card to the GY instead.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_MZONE)
	e2:SetTarget(s.lk_reptg)
	e2:SetValue(s.lk_repval)
	e2:SetOperation(s.lk_repop)
	c:RegisterEffect(e2)
	--Effect 3: At the start of the Damage Step, if this card attacked a face-down Defense Position monster:
	--Destroy that monster. You must control a face-up "Six Samurai" monster with a different name
	--to activate and to resolve this effect.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetCategory(CATEGORY_DESTROY)
	e3:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_F)
	e3:SetCode(EVENT_BATTLE_START)
	e3:SetCondition(s.descon)
	e3:SetTarget(s.destg)
	e3:SetOperation(s.desop)
	c:RegisterEffect(e3)
	--Effect 4: If this card would be destroyed, you can destroy another face-up "Six Samurai" monster you control instead.
	local e4=Effect.CreateEffect(c)
	e4:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_CONTINUOUS)
	e4:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e4:SetCode(EFFECT_DESTROY_REPLACE)
	e4:SetRange(LOCATION_MZONE)
	e4:SetTarget(s.desreptg)
	e4:SetOperation(s.desrepop)
	c:RegisterEffect(e4)
end
s.listed_series={SET_SIX_SAMURAI}

function s.matfilter(c,lc,sumtype,tp)
	return c:IsSetCard(SET_SIX_SAMURAI,lc,sumtype,tp)
end

--Effect 1: Unaffected by opponent's card effects
function s.efilter(e,te)
	return te:GetOwnerPlayer()~=e:GetHandlerPlayer()
end

--Effect 2: Protect linked "Six Samurai" monster(s) by sending this card to GY
function s.lk_filter(c,lg)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI) and lg:IsContains(c)
		and c:IsReason(REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.lk_reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	local lg=c:GetLinkedGroup()
	if chk==0 then return c:IsAbleToGrave() and eg:IsExists(s.lk_filter,1,c,lg) end
	return Duel.SelectEffectYesNo(tp,c,aux.Stringid(id,0)) --str1 in .cdb
end
function s.lk_repval(e,c)
	return s.lk_filter(c,e:GetHandler():GetLinkedGroup())
end
function s.lk_repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.SendtoGrave(e:GetHandler(),REASON_EFFECT|REASON_REPLACE)
end

--Effect 3: Attacked a face-down Defense Position monster while controlling a differently named "Six Samurai"
function s.diffname(c,code)
	return c:IsFaceup() and c:IsSetCard(SET_SIX_SAMURAI) and not c:IsCode(code)
end
function s.descon(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local d=Duel.GetAttackTarget()
	return c==Duel.GetAttacker() and d and d:IsFacedown() and d:IsDefensePos()
		and Duel.IsExistingMatchingCard(s.diffname,tp,LOCATION_MZONE,0,1,c,c:GetCode())
end
function s.destg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_DESTROY,Duel.GetAttackTarget(),1,0,0)
end
function s.desop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if not Duel.IsExistingMatchingCard(s.diffname,tp,LOCATION_MZONE,0,1,c,c:GetCode()) then return end
	local d=Duel.GetAttackTarget()
	if d and d:IsRelateToBattle() then
		Duel.Destroy(d,REASON_EFFECT)
	end
end

--Effect 4: Destroy another face-up "Six Samurai" monster you control instead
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