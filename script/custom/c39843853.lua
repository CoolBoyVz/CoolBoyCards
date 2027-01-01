--Legendary Shadow Six Samurai - Klesha
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local SET_SHIEN=0x20
local SET_SHI_EN=0x20 --"Shi En" setcode in EDOPro (Shien / Shi En share 0x20)
local CARD_GREAT_SHOGUN_SHIEN=63176202

function s.initial_effect(c)
	c:EnableReviveLimit()
	--Xyz Summon: 3 Level 5 monsters
	--Once per turn, you can also Xyz Summon by using 1 "Six Samurai" Synchro or Xyz Monster,
	--or "Great Shogun Shien" you control as material. (Transfer Xyz materials.)
	Xyz.AddProcedure(c,nil,5,3,s.ovfilter,aux.Stringid(id,0),3,s.xyzop) --str1 in .cdb
	--Effect 1: Once per turn: You can target 1 "Six Samurai" or "Shien" monster in your GY;
	--attach it to this card as material.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetType(EFFECT_TYPE_IGNITION)
	e1:SetProperty(EFFECT_FLAG_CARD_TARGET)
	e1:SetRange(LOCATION_MZONE)
	e1:SetCountLimit(1)
	e1:SetTarget(s.attg)
	e1:SetOperation(s.atop)
	c:RegisterEffect(e1)
	--Effect 2: Once per turn, when a card effect is activated (Quick Effect):
	--You can detach 1 material from this card; this card is unaffected by other card effects
	--until the end of the next turn, also apply the following effects in sequence, based on the detached material:
	--● "Shi En" card: Negate that effect.
	--● "Six Samurai" card: Destroy 1 card your opponent controls.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_DISABLE|CATEGORY_DESTROY)
	e2:SetType(EFFECT_TYPE_QUICK_O)
	e2:SetProperty(EFFECT_FLAG_DAMAGE_STEP|EFFECT_FLAG_DAMAGE_CAL)
	e2:SetCode(EVENT_CHAINING)
	e2:SetRange(LOCATION_MZONE)
	e2:SetCountLimit(1)
	e2:SetCost(s.discost)
	e2:SetTarget(s.distg)
	e2:SetOperation(s.disop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SIX_SAMURAI,SET_SHIEN}
s.listed_names={CARD_GREAT_SHOGUN_SHIEN}

--Alternate Xyz Summon: once per turn using 1 "Six Samurai" Synchro/Xyz or "Great Shogun Shien"
function s.ovfilter(c,tp,lc)
	return c:IsFaceup() and (c:IsCode(CARD_GREAT_SHOGUN_SHIEN)
		or (c:IsSetCard(SET_SIX_SAMURAI,lc,SUMMON_TYPE_XYZ,tp) and c:IsType(TYPE_SYNCHRO|TYPE_XYZ,lc,SUMMON_TYPE_XYZ,tp)))
end
function s.xyzop(e,tp,chk)
	if chk==0 then return Duel.GetFlagEffect(tp,id)==0 end
	Duel.RegisterFlagEffect(tp,id,RESET_PHASE|PHASE_END,0,1)
	return true
end

--Effect 1: Attach 1 "Six Samurai" or "Shien" monster from GY as material
function s.atfilter(c)
	return (c:IsSetCard(SET_SIX_SAMURAI) or c:IsSetCard(SET_SHIEN)) and c:IsType(TYPE_MONSTER)
end
function s.attg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	if chkc then return chkc:IsControler(tp) and chkc:IsLocation(LOCATION_GRAVE) and s.atfilter(chkc) end
	if chk==0 then return Duel.IsExistingTarget(s.atfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_XMATERIAL)
	Duel.SelectTarget(tp,s.atfilter,tp,LOCATION_GRAVE,0,1,1,nil)
end
function s.atop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	local tc=Duel.GetFirstTarget()
	if c:IsRelateToEffect(e) and tc and tc:IsRelateToEffect(e) and not tc:IsImmuneToEffect(e) then
		Duel.Overlay(c,tc)
	end
end

--Effect 2: Detach 1 material, gain immunity until end of next turn, apply bonus effects based on detached material
function s.discost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:CheckRemoveOverlayCard(tp,1,REASON_COST) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVEXYZ)
	local g=c:GetOverlayGroup():Select(tp,1,1,nil)
	local tc=g:GetFirst()
	local flags=0
	if tc:IsSetCard(SET_SHI_EN) then flags=flags|1 end
	if tc:IsSetCard(SET_SIX_SAMURAI) then flags=flags|2 end
	e:SetLabel(flags)
	Duel.SendtoGrave(g,REASON_COST)
	Duel.RaiseSingleEvent(c,EVENT_DETACH_MATERIAL,e,0,tp,tp,0)
end
function s.distg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	if (e:GetLabel()&1)~=0 then
		Duel.SetOperationInfo(0,CATEGORY_DISABLE,eg,1,0,0)
	end
	if (e:GetLabel()&2)~=0 then
		local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
		if #g>0 then
			Duel.SetOperationInfo(0,CATEGORY_DESTROY,g,1,0,0)
		end
	end
end
function s.disop(e,tp,eg,ep,ev,re,r,rp)
	local c=e:GetHandler()
	if c:IsRelateToEffect(e) and c:IsFaceup() then
		--Unaffected by other card effects until the end of the next turn
		local e1=Effect.CreateEffect(c)
		e1:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
		e1:SetType(EFFECT_TYPE_SINGLE)
		e1:SetProperty(EFFECT_FLAG_SINGLE_RANGE|EFFECT_FLAG_CLIENT_HINT)
		e1:SetCode(EFFECT_IMMUNE_EFFECT)
		e1:SetRange(LOCATION_MZONE)
		e1:SetValue(s.efilter)
		e1:SetReset(RESET_EVENT|RESETS_STANDARD|RESET_PHASE|PHASE_END,2)
		c:RegisterEffect(e1)
	end
	local flags=e:GetLabel()
	--"Shi En" card: Negate that effect
	if (flags&1)~=0 then
		Duel.NegateEffect(ev)
	end
	--"Six Samurai" card: Destroy 1 card your opponent controls
	if (flags&2)~=0 then
		local g=Duel.GetFieldGroup(tp,0,LOCATION_ONFIELD)
		if #g>0 then
			Duel.BreakEffect()
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_DESTROY)
			local dg=g:Select(tp,1,1,nil)
			Duel.Destroy(dg,REASON_EFFECT)
		end
	end
end
function s.efilter(e,te)
	return te:GetOwner()~=e:GetOwner()
end